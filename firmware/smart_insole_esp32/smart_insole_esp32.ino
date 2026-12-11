/**
 * Adaptive Smart Insole — ESP32 Firmware (10 Hz Real Sensor Streaming)
 *
 * Libraries required:
 *   - NimBLE-Arduino (h2zero)
 *   - WebSockets (Links2004 / Markus Sattler)
 *   - ArduinoJson (bblanchon)
 *   - OneWire + DallasTemperature
 *   - Wire (built-in) for MPU6050
 */

#include <Arduino.h>
#include <Wire.h>
#include <OneWire.h>
#include <DallasTemperature.h>
#include <ArduinoJson.h>

#include "config.h"

#if (TRANSPORT_MODE == TRANSPORT_MODE_BLE) || (TRANSPORT_MODE == TRANSPORT_MODE_BOTH)
#include <NimBLEDevice.h>
#endif

#if (TRANSPORT_MODE == TRANSPORT_MODE_WIFI) || (TRANSPORT_MODE == TRANSPORT_MODE_BOTH)
#include <WiFi.h>
#include <ESPmDNS.h>
#include <WebSocketsServer.h>
#endif

// ---- Sensors ----
static const uint8_t FSR_PINS[5] = {
  PIN_FSR_BT, PIN_FSR_MF, PIN_FSR_LF, PIN_FSR_MID, PIN_FSR_HEEL
};

OneWire oneWire(PIN_DS18B20);
DallasTemperature ds18b20(&oneWire);

static const uint8_t MPU6050_ADDR = 0x68;
static float accelMagWindow[10] = {0};
static uint8_t accelWinIdx = 0;
static bool accelWinFilled = false;

// ---- State ----
static uint16_t seqCounter = 0;
static uint8_t wetFlag = 0;
static float lastTempC = 30.0f;
static uint32_t lastSampleMs = 0;
static uint32_t lastTempReqMs = 0;
static uint32_t hapticOffMs = 0;

void triggerHaptic(uint32_t durationMs) {
  if (durationMs == 0) return;
  if (durationMs > 5000) durationMs = 5000;
  digitalWrite(PIN_HAPTIC, HIGH);
  hapticOffMs = millis() + durationMs;
}

// ---- BLE ----
#if (TRANSPORT_MODE == TRANSPORT_MODE_BLE) || (TRANSPORT_MODE == TRANSPORT_MODE_BOTH)
static NimBLECharacteristic* pNotifyChar = nullptr;
static bool bleClientConnected = false;

class InsoleServerCallbacks : public NimBLEServerCallbacks {
  void onConnect(NimBLEServer* pServer, NimBLEConnInfo& connInfo) override {
    bleClientConnected = true;
  }
  void onDisconnect(NimBLEServer* pServer, NimBLEConnInfo& connInfo, int reason) override {
    bleClientConnected = false;
    NimBLEDevice::startAdvertising();
  }
};

class ControlCallbacks : public NimBLECharacteristicCallbacks {
  void onWrite(NimBLECharacteristic* pCharacteristic, NimBLEConnInfo& connInfo) override {
    std::string val = pCharacteristic->getValue();
    if (val.size() >= 2 && static_cast<uint8_t>(val[0]) == 0x01) {
      uint8_t n = static_cast<uint8_t>(val[1]);
      triggerHaptic(static_cast<uint32_t>(n) * 100UL);
    }
  }
};

void setupBle() {
  NimBLEDevice::init(BLE_DEVICE_NAME);
  NimBLEServer* pServer = NimBLEDevice::createServer();
  pServer->setCallbacks(new InsoleServerCallbacks());

  NimBLEService* pService = pServer->createService(BLE_SERVICE_UUID);
  pNotifyChar = pService->createCharacteristic(
    BLE_DATA_NOTIFY_UUID,
    NIMBLE_PROPERTY::NOTIFY
  );
  NimBLECharacteristic* pCtrlChar = pService->createCharacteristic(
    BLE_CONTROL_WRITE_UUID,
    NIMBLE_PROPERTY::WRITE
  );
  pCtrlChar->setCallbacks(new ControlCallbacks());
  pService->start();

  NimBLEAdvertising* pAdv = NimBLEDevice::getAdvertising();
  pAdv->setName(BLE_DEVICE_NAME);
  pAdv->addServiceUUID(BLE_SERVICE_UUID);
  pAdv->enableScanResponse(true);
  pAdv->start();
}
#endif

// ---- Wi-Fi + WebSocket ----
#if (TRANSPORT_MODE == TRANSPORT_MODE_WIFI) || (TRANSPORT_MODE == TRANSPORT_MODE_BOTH)
WebSocketsServer webSocket(WIFI_WS_PORT);

void onWsEvent(uint8_t num, WStype_t type, uint8_t* payload, size_t length) {
  if (type == WStype_TEXT) {
    JsonDocument doc;
    DeserializationError err = deserializeJson(doc, payload, length);
    if (err) return;
    const char* cmd = doc["cmd"] | "";
    if (strcmp(cmd, "haptic") == 0) {
      uint32_t ms = doc["ms"] | 300;
      triggerHaptic(ms);
    } else if (strcmp(cmd, "ping") == 0) {
      webSocket.sendTXT(num, "{\"type\":\"pong\"}");
    }
  }
}

void setupWifi() {
  WiFi.mode(WIFI_STA);
  WiFi.begin(WIFI_STA_SSID, WIFI_STA_PASSWORD);
  uint32_t start = millis();
  while (WiFi.status() != WL_CONNECTED && (millis() - start) < WIFI_STA_TIMEOUT_MS) {
    delay(200);
  }

  if (WiFi.status() != WL_CONNECTED) {
    WiFi.mode(WIFI_AP);
    WiFi.softAP(WIFI_SOFTAP_SSID, WIFI_SOFTAP_PASS);
    Serial.print("SoftAP started at: ");
    Serial.println(WiFi.softAPIP());
  } else {
    Serial.print("STA connected IP: ");
    Serial.println(WiFi.localIP());
    if (MDNS.begin(WIFI_MDNS_HOSTNAME)) {
      MDNS.addService("ws", "tcp", WIFI_WS_PORT);
    }
  }

  webSocket.begin();
  webSocket.onEvent(onWsEvent);
}
#endif

// ---- Sensor Helpers ----
uint16_t readOversampledAdc(uint8_t pin) {
  uint32_t sum = 0;
  for (uint8_t i = 0; i < FSR_OVERSAMPLE_COUNT; i++) {
    sum += analogRead(pin);
  }
  return static_cast<uint16_t>(sum / FSR_OVERSAMPLE_COUNT);
}

void initMpu6050() {
  Wire.begin(PIN_I2C_SDA, PIN_I2C_SCL);
  Wire.beginTransmission(MPU6050_ADDR);
  Wire.write(0x6B); // PWR_MGMT_1
  Wire.write(0x00); // wake up
  uint8_t err = Wire.endTransmission(true);
  if (err == 0) {
    Serial.println("MPU6050 detected at 0x68");
  } else {
    Serial.print("MPU6050 init error: ");
    Serial.println(err);
  }
}

float readAccelMagnitudeG() {
  Wire.beginTransmission(MPU6050_ADDR);
  Wire.write(0x3B); // ACCEL_XOUT_H
  if (Wire.endTransmission(false) != 0) return 1.0f;
  Wire.requestFrom(MPU6050_ADDR, static_cast<uint8_t>(6), static_cast<uint8_t>(true));
  if (Wire.available() < 6) return 1.0f;

  int16_t ax = (Wire.read() << 8) | Wire.read();
  int16_t ay = (Wire.read() << 8) | Wire.read();
  int16_t az = (Wire.read() << 8) | Wire.read();

  float gx = ax / 16384.0f;
  float gy = ay / 16384.0f;
  float gz = az / 16384.0f;
  return sqrtf(gx * gx + gy * gy + gz * gz);
}

uint8_t classifyActivity(uint32_t fsrSum, float accelMag) {
  accelMagWindow[accelWinIdx] = accelMag;
  accelWinIdx = (accelWinIdx + 1) % 10;
  if (accelWinIdx == 0) accelWinFilled = true;

  uint8_t count = accelWinFilled ? 10 : accelWinIdx;
  float mean = 0.0f;
  for (uint8_t i = 0; i < count; i++) mean += accelMagWindow[i];
  mean /= (count > 0 ? count : 1);

  float var = 0.0f;
  for (uint8_t i = 0; i < count; i++) {
    float d = accelMagWindow[i] - mean;
    var += d * d;
  }
  var /= (count > 0 ? count : 1);

  if (fsrSum > 1500 && var > ACCEL_VAR_WALK_THRESH) return 2; // walking
  if (fsrSum > FSR_SUM_STAND_THRESH) return 1; // standing
  return 0; // resting
}

void setup() {
  Serial.begin(115200);
  pinMode(PIN_HAPTIC, OUTPUT);
  digitalWrite(PIN_HAPTIC, LOW);

  analogReadResolution(12);
  analogSetAttenuation(ADC_11db);

  ds18b20.begin();
  Serial.print("DS18B20 sensors found: ");
  Serial.println(ds18b20.getDeviceCount());
  ds18b20.setWaitForConversion(false);
  ds18b20.requestTemperatures();
  lastTempReqMs = millis();

  initMpu6050();

#if (TRANSPORT_MODE == TRANSPORT_MODE_BLE) || (TRANSPORT_MODE == TRANSPORT_MODE_BOTH)
  setupBle();
#endif
#if (TRANSPORT_MODE == TRANSPORT_MODE_WIFI) || (TRANSPORT_MODE == TRANSPORT_MODE_BOTH)
  setupWifi();
#endif
}

void loop() {
  uint32_t now = millis();

  if (hapticOffMs != 0 && static_cast<int32_t>(now - hapticOffMs) >= 0) {
    digitalWrite(PIN_HAPTIC, LOW);
    hapticOffMs = 0;
  }

#if (TRANSPORT_MODE == TRANSPORT_MODE_WIFI) || (TRANSPORT_MODE == TRANSPORT_MODE_BOTH)
  webSocket.loop();
#endif

  if (now - lastTempReqMs >= 1000) {
    float t = ds18b20.getTempCByIndex(0);
    if (t > -20.0f && t < 80.0f) {
      lastTempC = t;
    }
    ds18b20.requestTemperatures();
    lastTempReqMs = now;
  }

  if (now - lastSampleMs < SAMPLE_INTERVAL_MS) return;
  lastSampleMs = now;

  uint16_t fsr[5];
  uint32_t fsrSum = 0;
  for (uint8_t i = 0; i < 5; i++) {
    fsr[i] = readOversampledAdc(FSR_PINS[i]);
    fsrSum += fsr[i];
  }

  uint16_t moistRaw = readOversampledAdc(PIN_MOISTURE);
  if (wetFlag == 0 && moistRaw < MOISTURE_WET_ENTER) {
    wetFlag = 1;
  } else if (wetFlag == 1 && moistRaw > MOISTURE_WET_EXIT) {
    wetFlag = 0;
  }

  float accelMag = readAccelMagnitudeG();
  uint8_t act = classifyActivity(fsrSum, accelMag);
  uint16_t seq = seqCounter++;

#if (TRANSPORT_MODE == TRANSPORT_MODE_BLE) || (TRANSPORT_MODE == TRANSPORT_MODE_BOTH)
  if (bleClientConnected && pNotifyChar != nullptr) {
    uint8_t pkt[16];
    for (uint8_t i = 0; i < 5; i++) {
      pkt[i * 2] = static_cast<uint8_t>(fsr[i] & 0xFF);
      pkt[i * 2 + 1] = static_cast<uint8_t>((fsr[i] >> 8) & 0xFF);
    }
    int16_t tempX100 = static_cast<int16_t>(roundf(lastTempC * 100.0f));
    pkt[10] = static_cast<uint8_t>(tempX100 & 0xFF);
    pkt[11] = static_cast<uint8_t>((tempX100 >> 8) & 0xFF);
    pkt[12] = wetFlag;
    pkt[13] = act;
    pkt[14] = static_cast<uint8_t>(seq & 0xFF);
    pkt[15] = static_cast<uint8_t>((seq >> 8) & 0xFF);
    pNotifyChar->setValue(pkt, 16);
    pNotifyChar->notify();
  }
#endif

#if (TRANSPORT_MODE == TRANSPORT_MODE_WIFI) || (TRANSPORT_MODE == TRANSPORT_MODE_BOTH)
  JsonDocument doc;
  doc["seq"] = seq;
  doc["ms"] = now;
  JsonArray arr = doc["fsr"].to<JsonArray>();
  for (uint8_t i = 0; i < 5; i++) arr.add(fsr[i]);
  doc["temp"] = serialized(String(lastTempC, 2));
  doc["wet"] = wetFlag;
  doc["act"] = act;

  String jsonOut;
  serializeJson(doc, jsonOut);
  webSocket.broadcastTXT(jsonOut);
#endif
}
