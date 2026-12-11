# Adaptive Smart Insole System

Preventive plantar foot-load monitoring companion app (Flutter 3.x) + ESP32 firmware.

> **Disclaimer:** This system is a preventive foot-load monitoring and decision-support tool, **not** a diagnostic or medical device. All data remains on-device.

---

## 1. Setup

### Flutter App
```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter run
```

### ESP32 Firmware
Open `firmware/smart_insole_esp32/smart_insole_esp32.ino` in Arduino IDE / PlatformIO, install `NimBLE-Arduino`, `WebSockets`, `ArduinoJson`, `OneWire`, and `DallasTemperature`, edit `config.h`, and flash to an ESP32 DevKit.

---

## 2. Wiring Table

| Signal | ESP32 Pin | Notes |
|---|---|---|
| FSR 1 — Big Toe (BT) | `GPIO36` (ADC1_CH0) | 10 kΩ divider |
| FSR 2 — Medial Forefoot (MF) | `GPIO39` (ADC1_CH3) | 10 kΩ divider |
| FSR 3 — Lateral Forefoot (LF) | `GPIO34` (ADC1_CH6) | 10 kΩ divider |
| FSR 4 — Midfoot (MID) | `GPIO35` (ADC1_CH7) | 10 kΩ divider |
| FSR 5 — Heel (HEEL) | `GPIO32` (ADC1_CH4) | 10 kΩ divider |
| Capacitive Moisture | `GPIO33` (ADC1_CH5) | Thresholded w/ hysteresis |
| DS18B20 Temperature | `GPIO4` | 4.7 kΩ pull-up |
| MPU6050 I2C | `GPIO21` (SDA), `GPIO22` (SCL) | 3.3V |
| Haptic Motor | `GPIO25` | Transistor driver |

---

## 3. Protocol Specifications

### A) BLE GATT (`SmartInsole`)
- **Service UUID:** `7a1f0001-5b3c-4e8a-9d21-0c5f1a2b3c4d`
- **Data NOTIFY (`7a1f0002-...`):** 16-byte little-endian at ~10 Hz:
  - Bytes `0..9`: 5× `uint16` raw ADC (0–4095) `[BT, MF, LF, MID, HEEL]`
  - Bytes `10..11`: `int16` temp × 100 (°C)
  - Byte `12`: `uint8` wet (`0` or `1`)
  - Byte `13`: `uint8` activity (`0` rest, `1` stand, `2` walk)
  - Bytes `14..15`: `uint16` sequence number
- **Control WRITE (`7a1f0003-...`):** `[0x01, n]` triggers haptic for `n × 100 ms`.

### B) Wi-Fi WebSocket (`ws://<ip>:81/`)
- **Discovery:** mDNS `smartinsole.local` or SoftAP `"SmartInsole-AP"` (`192.168.4.1`).
- **Telemetry Frame:** `{"seq":123,"ms":456789,"fsr":[r1,r2,r3,r4,r5],"temp":34.52,"wet":0,"act":2}`
- **Commands:** `{"cmd":"haptic","ms":300}`, `{"cmd":"ping"}`

### C) Bluetooth Classic SPP
Documented as future work; BLE GATT and Wi-Fi WebSocket are active.

---

## 4. Plain-Language Metric Explanations
- **PEI (Pressure Exposure Index):** Cumulative gait-weighted pressure above threshold in Weighted Exposure Units (WEU). `PEI60` is the rolling 60-minute exposure.
- **ARM (Adaptive Risk Memory, 0–100):** Tissue fatigue memory; rises during exposure (amplified by warmth/moisture), decays during rest/offloading, and decays with an 8-hour time constant across sessions.
- **PRI (Pressure Recovery Index, 0–100):** Higher is better; measures offloading frequency (`u < 0.20`) and break recency over the last 10 minutes.
- **PTR (Predictive Time-to-Risk):** Estimated minutes until the rolling stress budget is exhausted at the current pace (`Stable` when drain < 0.02).
- **FLRI (Foot Loading Risk Index, 0–100):** Worst-zone-preserving overall risk score (`FLRI >= max(rho_i)`). Low `< 35`, Moderate `35–65`, High `> 65`.

---

## 5. System Flowcharts

### (a) System Architecture
```mermaid
flowchart LR
  S["5 FSRs + DS18B20 + Moisture + MPU6050"] --> ESP["ESP32 Firmware (10 Hz)"]
  ESP -->|"BLE GATT / Wi-Fi WS"| TM["TransportManager"]
  TM -->|"SensorReading"| SP["SignalPipeline (F1-F16)"]
  SP -->|"10 Hz"| UI["Live Dashboard & Heatmap"]
  SP -->|"1 Hz"| AE["AlertEngine (N/M Hysteresis)"]
  SP -->|"1 Hz"| DB["Drift SQLite DB"]
  AE -->|"Banner / Notif / Haptic"| UI
```

### (b) Data Pipeline (Per Reading & 1 Hz Tick)
```mermaid
flowchart TD
  R["SensorReading (10 Hz)"] --> V["Validate seq & range"]
  V --> F1["F1-F3: Normalize, Smooth (alpha=0.35), Relative u_i"]
  F1 --> F4["F4-F6: Temp/Wet Modifiers -> Rate e_i -> PEI / PEI60"]
  F4 --> F7["F7-F10: ARM -> Stress Budget -> PRI -> PTR"]
  F7 --> F11["F11-F13: Sustained L_i -> Zone Risk rho_i -> FLRI"]
  F11 --> F14["F14-F16: Confidence, COP, Steps, Context Flags"]
  F14 -->|"1 Hz Tick"| AE["AlertEngine + 1 Hz SQLite Persist"]
```

### (c) Calibration Wizard Flow
```mermaid
flowchart LR
  Z["Step 1: Zero (5 s foot off) -> z_i"] --> ST["Step 2: Stand (15 s)"]
  ST --> W["Step 3: Walk (90 s) -> B_i (90th pct) & T0"]
  W --> U{"Unloaded Zone?"}
  U -->|"Yes"| F["Flag Zone + Default B_i=0.5"]
  U -->|"No"| SAV["Save CalibrationProfile"]
  F --> SAV
```

### (d) Alert Hysteresis State Machine
```mermaid
stateDiagram-v2
  [*] --> Normal
  Normal --> Advisory: "L_cand == 1 for N=3 ticks & conf >= 0.6"
  Normal --> Warning: "L_cand == 2 for N=3 ticks & conf >= 0.6"
  Advisory --> Warning: "L_cand == 2 for N=3 ticks & conf >= 0.6"
  Advisory --> Normal: "L_cand < 1 for M=5 ticks"
  Warning --> Advisory: "L_cand < 2 for M=5 ticks"
```

### (e) Connection State Machine
```mermaid
stateDiagram-v2
  [*] --> Disconnected
  Disconnected --> Connecting: "BLE / Wi-Fi Connect"
  Connecting --> Connected: "Stream Ready"
  Connected --> Reconnecting: "Link Lost"
  Reconnecting --> Connecting: "Backoff 1s..30s"
  Connected --> Disconnected: "Manual Disconnect"
```

### (f) Firmware Loop
```mermaid
flowchart TD
  L["loop()"] --> H["Update Haptic Timer (GPIO25)"]
  H --> W["webSocket.loop()"]
  W --> T{"1000 ms?"}
  T -->|"Yes"| DS["Read & Request DS18B20"]
  T -->|"No"| S{"100 ms (10 Hz)?"}
  DS --> S
  S -->|"Yes"| ADC["Read 5x ADC1 (4x oversample) + Moisture + MPU6050"]
  ADC --> ACT["Classify Activity (Walk / Stand / Rest)"]
  ACT --> TX["Send 16B BLE Notify & JSON WS Frame"]
```
