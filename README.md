# Adaptive Smart Insole

An end-to-end **preventive diabetic foot ulcer (DFU) foot-load monitoring system** combining an **ESP32 wearable sensor insole** (10 Hz BLE GATT + Wi-Fi WebSocket streaming) with a **Flutter 3.x companion app** featuring adaptive per-zone baseline learning, real-time plantar pressure visualization, consumer-friendly analytics, and on-device data persistence.

> **Preventive Decision-Support Notice:** This software is designed for preventive foot-load awareness and self-monitoring only. It is **not** a medical device and does not diagnose, treat, cure, or prevent any medical condition.

---

## Key Features

- **Real-Time Plantar Telemetry (10 Hz):**
  - Interactive 5-zone anatomical foot heatmap (**Big Toe**, **Medial Forefoot**, **Lateral Forefoot**, **Midfoot**, **Heel**) with Center-of-Pressure (COP) trail and worst-zone pulse indicator.
  - **Foot Load Risk Index (FLRI, 0–100)** gauge separated into **Low**, **Moderate**, and **High** bands.
  - **Foot Comfort Reserve (%)**, step count, cadence, insole temperature (°C), moisture status, and posture classification (**Rest / Stand / Walk**).
- **Adaptive Per-Zone Baseline Learning:**
  - Pure-Dart `SignalPipeline` (F1–F16) continuously learns the user's normal standing/walking pressure per zone (`tau = 45 s`) while pausing adaptation during acute overload or saturation.
  - Robust posture separation across **Sitting**, **Normal Standing**, **Hard Standing**, and **Single-Zone Focal Load**.
- **Fast 2-Step Calibration + Preset Fallback:**
  - Guided **Zero Offset (5 s)** + **Standing Baseline (10 s)** wizard with live 5-zone sensor activity bars.
  - Built-in **1 kΩ Hardware Preset** (`CalibrationProfile.hardwarePreset()`) accessible directly from **More → Use Default Calibration Values** or the Calibration screen.
- **Anti-Spam Preventive Alert Engine:**
  - Hysteresis-gated alerts with confidence checks, 5-minute per-zone cooldowns, snooze support, and optional ESP32 haptic feedback—staying silent during normal standing (`Moderate`) and alerting only on sustained high load.
- **Consumer-Friendly Analysis & Foot Areas:**
  - Plain-language summaries (*How Your Feet Did*, *What This Means for You*), load-over-time trend charts, hourly exposure breakdown, weight balance bars, COP density map, and 28-day peak calendar.
- **100% On-Device Privacy & Export:**
  - Local **Drift (SQLite)** storage for sessions, 1 Hz telemetry, and alert history.
  - Export sessions to **CSV** or **PDF** reports, and replay recorded CSV sessions offline.

---

## Hardware Architecture (ESP32)

### Pinout (`firmware/smart_insole_esp32/config.h`)

All analog sensors use **ADC1** channels for full coexistence with Wi-Fi + BLE.

| Component | Signal / Zone | ESP32 GPIO | Notes |
| :--- | :--- | :--- | :--- |
| FSR 1 | Big Toe (`BT`) | `GPIO 35` (`ADC1_CH7`) | `1 kΩ` pull-down divider |
| FSR 2 | Medial Forefoot (`MF`) | `GPIO 32` (`ADC1_CH4`) | `1 kΩ` pull-down divider |
| FSR 3 | Lateral Forefoot (`LF`) | `GPIO 34` (`ADC1_CH6`) | `1 kΩ` pull-down divider |
| FSR 4 | Midfoot (`MID`) | `GPIO 33` (`ADC1_CH5`) | `1 kΩ` pull-down divider |
| FSR 5 | Heel (`HEEL`) | `GPIO 36` (`ADC1_CH0`) | `1 kΩ` pull-down divider |
| Moisture | Capacitive Probe | `GPIO 39` (`ADC1_CH3`) | Hysteresis thresholds `800 / 1200` |
| DS18B20 | Temperature (`DATA`) | `GPIO 25` | `4.7 kΩ` pull-up to `3V3` |
| MPU6050 | Accelerometer (`SDA` / `SCL`) | `GPIO 21` / `GPIO 22` | `AD0` tied to `GND` (`0x68`), `3V3` |
| Haptic | Vibration Motor Gate | `GPIO 4` | Active-HIGH transistor driver |

---

## Communication Protocol

### BLE GATT (`SmartInsole`)
- **Service UUID:** `7a1f0001-5b3c-4e8a-9d21-0c5f1a2b3c4d`
- **Data Notify UUID:** `7a1f0002-5b3c-4e8a-9d21-0c5f1a2b3c4d` (16-byte little-endian frame @ 10 Hz)
  - Bytes `0..9`: `uint16[5]` raw 12-bit FSR values `[BT, MF, LF, MID, HEEL]`
  - Bytes `10..11`: `int16` temperature (`tempC * 100`)
  - Byte `12`: `uint8` wet flag (`0` / `1`)
  - Byte `13`: `uint8` activity (`0 = Rest`, `1 = Stand`, `2 = Walk`)
  - Bytes `14..15`: `uint16` packet sequence counter
- **Control Write UUID:** `7a1f0003-5b3c-4e8a-9d21-0c5f1a2b3c4d`
  - `[0x01, n]` triggers haptic pulse for `n * 100 ms`.

### Wi-Fi WebSocket (Port `81`)
- Connects to configured STA network (with mDNS `smartinsole.local`) or falls back to SoftAP (`SmartInsole-AP` / `smartinsole123` at `192.168.4.1:81`).
- Streams JSON frames: `{"seq": 1, "ms": 1234, "fsr": [...], "temp": 30.25, "wet": 0, "act": 1}`

---

## Project Structure

```text
├── firmware/
│   └── smart_insole_esp32/
│       ├── config.h                  # Pinout, BLE UUIDs, Wi-Fi & threshold constants
│       ├── smart_insole_esp32.ino    # 10 Hz BLE + Wi-Fi sensor streaming firmware
│       └── README.md
├── lib/
│   ├── core/                         # Constants, theme, Riverpod providers, GoRouter
│   ├── domain/                       # Pure-Dart analytics (F1-F16), AlertEngine, CalibrationProcessor
│   ├── data/                         # BLE/Wi-Fi transports, Drift SQLite DB, CSV/PDF export
│   └── features/                     # Live Dashboard, Foot Areas, Analysis, Alerts, Calibration, More
├── test/                             # Unit, parser, transport, widget, and golden tests
└── docs/                             # Architecture notes, checklist, and design assumptions
```

---

## Getting Started

### 1. Flutter App
```bash
# Install dependencies
flutter pub get

# Run static analysis
flutter analyze

# Run all unit, widget, and golden tests
flutter test

# Build debug APK
flutter build apk --debug
```

### 2. ESP32 Firmware
1. Open `firmware/smart_insole_esp32/smart_insole_esp32.ino` in **Arduino IDE** (with `config.h` in the same folder).
2. Install required libraries via Library Manager:
   - `NimBLE-Arduino` (h2zero)
   - `WebSockets` (Links2004)
   - `ArduinoJson` (bblanchon)
   - `OneWire` & `DallasTemperature`
3. Select your **ESP32 Dev Module**, flash at `115200` baud, and verify `DS18B20 sensors found: 1` and `MPU6050 detected at 0x68` in Serial Monitor.

---

## License

This project is provided for research, prototyping, and educational use.
