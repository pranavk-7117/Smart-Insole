# Adaptive Smart Insole — ESP32 Firmware

## Wiring Table (ADC1-Safe for Simultaneous Wi-Fi & BLE)

| Signal | ESP32 Pin | Notes |
|---|---|---|
| FSR — Big Toe (`FSR_TOE`) | `GPIO35` (ADC1_CH7) | 10 kΩ pull-down voltage divider |
| FSR — Medial Forefoot (`FSR_MEDIAL`) | `GPIO32` (ADC1_CH4) | 10 kΩ pull-down voltage divider |
| FSR — Lateral Forefoot (`FSR_LATERAL`) | `GPIO34` (ADC1_CH6) | 10 kΩ pull-down voltage divider |
| FSR — Midfoot (`FSR_MIDFOOT`) | `GPIO33` (ADC1_CH5) | 10 kΩ pull-down voltage divider |
| FSR — Heel (`FSR_HEEL`) | `GPIO36` (VP / ADC1_CH0) | 10 kΩ pull-down voltage divider |
| Capacitive Moisture | `GPIO39` (VN / ADC1_CH3) | Analog output, thresholded with hysteresis |
| DS18B20 Temperature | `GPIO4` | 1-Wire with 4.7 kΩ pull-up to 3.3V |
| MPU6050 SDA | `GPIO21` | I2C Data |
| MPU6050 SCL | `GPIO22` | I2C Clock |
| Haptic Motor | `GPIO25` | Via NPN/MOSFET driver + flyback diode |

> **Important:** All analog sensors use **ADC1** pins because **ADC2** is unavailable on ESP32 when Wi-Fi is active.

## Configuration (`config.h`)
- `TRANSPORT_MODE`: `TRANSPORT_MODE_BLE`, `TRANSPORT_MODE_WIFI`, or `TRANSPORT_MODE_BOTH` (default).
- Update `WIFI_STA_SSID` and `WIFI_STA_PASSWORD` for your local network. If STA connection times out (8 s), the ESP32 falls back to SoftAP `"SmartInsole-AP"` (`192.168.4.1`, WebSocket port `81`).

## Required Arduino Libraries
1. `NimBLE-Arduino`
2. `WebSockets` (by Markus Sattler)
3. `ArduinoJson`
4. `OneWire` & `DallasTemperature`
