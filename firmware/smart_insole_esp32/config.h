#pragma once

// Transport modes: 1 = BLE only, 2 = WIFI only, 3 = BOTH
#define TRANSPORT_MODE_BLE  1
#define TRANSPORT_MODE_WIFI 2
#define TRANSPORT_MODE_BOTH 3

// Default: BOTH BLE GATT + Wi-Fi WebSocket
#ifndef TRANSPORT_MODE
#define TRANSPORT_MODE TRANSPORT_MODE_BOTH
#endif

// ---- BLE GATT Configuration ----
#define BLE_DEVICE_NAME       "SmartInsole"
#define BLE_SERVICE_UUID      "7a1f0001-5b3c-4e8a-9d21-0c5f1a2b3c4d"
#define BLE_DATA_NOTIFY_UUID  "7a1f0002-5b3c-4e8a-9d21-0c5f1a2b3c4d"
#define BLE_CONTROL_WRITE_UUID "7a1f0003-5b3c-4e8a-9d21-0c5f1a2b3c4d"

// ---- Wi-Fi Configuration ----
#define WIFI_STA_SSID         "YOUR_HOME_WIFI_SSID"
#define WIFI_STA_PASSWORD     "YOUR_HOME_WIFI_PASSWORD"
#define WIFI_STA_TIMEOUT_MS   8000

#define WIFI_SOFTAP_SSID      "SmartInsole-AP"
#define WIFI_SOFTAP_PASS      "smartinsole123"
#define WIFI_MDNS_HOSTNAME    "smartinsole"
#define WIFI_WS_PORT          81

// ---- GPIO Pin Assignments (ADC1 only for Wi-Fi coexistence) ----
#define FSR_HEEL              36  // Heel (VP / ADC1_CH0)
#define FSR_MIDFOOT           33  // Midfoot (ADC1_CH5)
#define FSR_TOE               35  // Big Toe (ADC1_CH7)
#define FSR_LATERAL           34  // Lateral Forefoot (ADC1_CH6)
#define FSR_MEDIAL            32  // Medial Forefoot (ADC1_CH4)

// App packet order: [big_toe, medial_forefoot, lateral_forefoot, midfoot, heel]
#define PIN_FSR_BT            FSR_TOE
#define PIN_FSR_MF            FSR_MEDIAL
#define PIN_FSR_LF            FSR_LATERAL
#define PIN_FSR_MID           FSR_MIDFOOT
#define PIN_FSR_HEEL          FSR_HEEL

#define PIN_MOISTURE          39  // Capacitive moisture (VN / ADC1_CH3)
#define PIN_DS18B20           25  // 1-Wire temperature sensor (4.7k pull-up to 3V3)
#define PIN_HAPTIC            4   // Haptic motor transistor gate

#define PIN_I2C_SDA           21  // MPU6050 SDA
#define PIN_I2C_SCL           22  // MPU6050 SCL

// ---- Sampling & Thresholds ----
#define SAMPLE_INTERVAL_MS    100 // 10 Hz
#define FSR_OVERSAMPLE_COUNT  4

// Moisture hysteresis (12-bit ADC: lower reading = wetter on typical capacitive probe)
#define MOISTURE_WET_ENTER    800
#define MOISTURE_WET_EXIT     1200

// On-device activity classification thresholds
#define ACCEL_VAR_WALK_THRESH 0.015f // g^2 variance over 1s (10 samples)
#define FSR_SUM_STAND_THRESH  10500  // Midpoint between sitting (~8400) and standing (~12800)
