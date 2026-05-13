# GSDS - Ground Sensing and Detection System

An Arduino-based IoT sensor system for environmental monitoring and ground sensing applications. Part of the Wild Guard ecosystem for wildlife protection and monitoring.

## 🎯 Project Overview

GSDS is a ground-mounted sensor array designed to:
- Detect motion and vibrations
- Monitor environmental conditions (temperature, humidity, sound)
- Communicate sensor data via wireless protocols
- Integrate with cloud backend (Supabase)
- Support edge processing and local alerts

## 📁 Project Structure

```
GSDS_NEW/
├── GSDS01/
│   ├── GSDS01.ino              # Main Arduino sketch for sensor board v1
│   ├── config.h                # Hardware and connection configuration
│   ├── sensors/                # Sensor-specific libraries and drivers
│   │   ├── motion_sensor.cpp   # PIR/motion detection
│   │   ├── audio_sensor.cpp    # Sound level monitoring
│   │   ├── env_sensor.cpp      # Temperature/humidity (DHT22, BME280)
│   │   └── sensors.h           # Sensor header definitions
│   │
│   ├── communications/         # Wireless communication modules
│   │   ├── wifi.cpp            # WiFi connection (ESP8266/ESP32)
│   │   ├── mqtt.cpp            # MQTT protocol for data transmission
│   │   ├── lorawan.cpp         # LoRaWAN long-range communication
│   │   └── comm.h              # Communication header
│   │
│   ├── storage/                # Local data storage
│   │   ├── sdcard.cpp          # SD card logging
│   │   └── eeprom.cpp          # On-board EEPROM storage
│   │
│   ├── power/                  # Power management
│   │   └── battery.cpp         # Battery monitoring and low-power modes
│   │
│   └── utils/                  # Utility functions
│       ├── logger.cpp          # Debug logging
│       └── helpers.cpp         # Common helper functions
│
├── Authentication.txt          # API keys and authentication credentials (gitignored in production)
├── circuit_diagrams/           # Wiring diagrams and schematics
├── pcb_design/                 # PCB layout files (if applicable)
└── documentation/              # Hardware documentation and datasheets
```

## 🔧 Hardware Configuration

### Supported Microcontroller Boards

- **Arduino Uno/Nano** - Basic version with WiFi shield
- **ESP8266** - WiFi-enabled microcontroller
- **ESP32** - WiFi + Bluetooth, recommended for production
- **Arduino MKR WiFi 1010** - Arduino's IoT-focused board
- **Raspberry Pi Pico W** - Low-cost WiFi option

### Sensors

| Sensor | Type | Purpose | Pin |
|--------|------|---------|-----|
| PIR Motion Sensor | Digital Input | Detect motion/vibrations | D2 |
| Sound Level Sensor | Analog Input | Detect gunshots/loud sounds | A0 |
| DHT22/DHT11 | Digital | Temperature & Humidity | D3 |
| BME280 | I2C | Pressure & Altitude | SDA/SCL |
| GPS Module | UART | Location tracking | TX1/RX1 |
| SD Card Module | SPI | Data logging | D10-D13 |

### Communication Options

- **WiFi** (ESP8266/ESP32) - Direct cloud connection
- **MQTT** - Publish/subscribe to Supabase or MQTT broker
- **LoRaWAN** - Long-range, low-power communication
- **Cellular** (optional) - SIM800L module for SMS alerts

## 🚀 Getting Started

### Prerequisites

- Arduino IDE 1.8.19+ or VSCode + Arduino extension
- Board support packages installed for your MCU
- USB cable for programming
- Optional: WiFi/LoRa modules and sensors

### Installation Steps

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd GSDS_NEW
   ```

2. **Install Arduino Libraries**
   
   In Arduino IDE: `Sketch → Include Library → Manage Libraries`
   
   Required libraries:
   - WiFi (built-in for ESP8266/ESP32)
   - MQTT (PubSubClient)
   - DHT sensor library
   - Adafruit BME280
   - SD (built-in)
   - SPI (built-in)

   ```bash
   # Or install via command line:
   arduino-cli lib install "PubSubClient"
   arduino-cli lib install "DHT sensor library"
   arduino-cli lib install "Adafruit BME280 Library"
   ```

3. **Configure Hardware**
   
   Edit `GSDS01/config.h`:
   ```cpp
   #define BOARD_TYPE ESP32        // Or ARDUINO_NANO, ESP8266, etc.
   #define WIFI_SSID "your-ssid"
   #define WIFI_PASSWORD "your-password"
   #define MQTT_BROKER "mqtt.supabase.io"
   #define MQTT_PORT 8883
   ```

4. **Load Authentication**
   
   Update `Authentication.txt` with:
   - Supabase API keys
   - WiFi credentials
   - MQTT authentication
   - Device ID

5. **Upload Sketch**
   
   ```bash
   arduino-cli compile --fqbn esp32:esp32:esp32 GSDS01
   arduino-cli upload -p /dev/ttyUSB0 --fqbn esp32:esp32:esp32 GSDS01
   ```
   
   Or in Arduino IDE: `Sketch → Upload`

## 📊 Data Transmission

### MQTT Message Format

The device publishes sensor data in JSON:

```json
{
  "device_id": "GSDS01",
  "timestamp": "2024-05-13T10:30:45Z",
  "sensors": {
    "motion": 1,
    "sound_level": 65,
    "temperature": 25.5,
    "humidity": 60,
    "latitude": 7.8731,
    "longitude": 80.7718
  },
  "battery": 85,
  "signal_strength": -45
}
```

**Topic**: `wild_guard/devices/{device_id}/telemetry`

### Supabase Integration

Sensor data is synced to Supabase via:
1. MQTT bridge function
2. Direct REST API calls
3. WebSocket real-time updates

## ⚡ Power Management

### Battery Life Optimization

```cpp
// Sleep modes to reduce power consumption
void sleep_for_minutes(int minutes) {
  // ESP32 deep sleep: ~10μA consumption
  esp_sleep_enable_timer_wakeup(minutes * 60 * 1000000);
  esp_deep_sleep_start();
}

// Movement triggers wake
void setup_motion_wakeup() {
  pinMode(MOTION_PIN, INPUT_PULLUP);
  esp_sleep_enable_ext0_wakeup(MOTION_PIN, 1);
}
```

### Battery Levels

- **Full**: >90% (Normal operation)
- **Low**: 20-30% (Reduce WiFi frequency)
- **Critical**: <10% (Local storage only, alert sent)

## 🔐 Security

### Authentication

- **TLS/SSL** for MQTT connections
- **API Keys** stored in EEPROM (encrypted)
- **Device ID** for unique identification
- **Timestamp verification** to prevent replay attacks

### Example Secure MQTT Connection

```cpp
WiFiClientSecure espClient;
espClient.setCACert(ca_cert);  // CA certificate for broker
PubSubClient client(espClient);
```

## 🧪 Testing & Debugging

### Serial Monitor Output

```
[10:30:45] Device GSDS01 initialized
[10:30:46] Connecting to WiFi "WildGuard_5G"...
[10:30:48] WiFi connected (IP: 192.168.1.100)
[10:30:49] Connecting to MQTT broker...
[10:30:51] MQTT connected
[10:30:52] Motion detected!
[10:30:52] Publishing: {"motion":1, "sound_level":72}
[10:30:53] Received response: {"status":"received"}
```

Enable debug logging:

```cpp
#define DEBUG 1
#define DEBUG_LEVEL 2  // 0=errors, 1=warnings, 2=info, 3=verbose
```

### Testing Without Hardware

Use Arduino simulator or Wokwi online IDE:
- [Wokwi.com](https://wokwi.com) - Online Arduino simulator
- Test sensor logic without physical hardware
- Verify MQTT publishing logic

## 📈 Monitoring Dashboard

Access sensor data via:
1. **Supabase Dashboard** - Direct database queries
2. **Wild Guard Admin Panel** - Real-time visualizations
3. **MQTT Broker Web UI** - Message monitoring
4. **Arduino Serial Monitor** - Local debugging

## 🔄 OTA (Over-The-Air) Updates

Update device firmware without physical access:

```cpp
#include <ArduinoOTA.h>

void setup() {
  ArduinoOTA.setHostname("GSDS01");
  ArduinoOTA.begin();
}

void loop() {
  ArduinoOTA.handle();
}
```

Upload new firmware:
```bash
arduino-cli upload --network --network-password password \
  --fqbn esp32:esp32:esp32 GSDS01
```

## 🐛 Troubleshooting

| Issue | Solution |
|-------|----------|
| WiFi not connecting | Check SSID/password in config.h, verify WiFi signal |
| MQTT connection fails | Verify broker address, check TLS certificates |
| Sensor readings wrong | Calibrate sensors, verify pin connections |
| Battery drains quickly | Enable deep sleep, reduce WiFi frequency, check for loops |
| Upload fails | Select correct board type, check USB drivers |

## 📚 Component Datasheets

- [ESP32 Datasheet](https://www.espressif.com/sites/default/files/documentation/esp32_datasheet_en.pdf)
- [DHT22 Sensor](https://www.sparkfun.com/datasheets/Sensors/Temperature/DHT22.pdf)
- [BME280 Sensor](https://www.bosch-sensortec.com/media/boschsensortec/downloads/datasheets/bst-bme280-ds002.pdf)
- [SIM800L Module](https://simcom.ee/documents/SIM800/SIM800_Series_AT_Command_Manual_V1.09.pdf)

## 🤝 Contributing

1. Test on hardware before committing
2. Follow Arduino coding style
3. Add comments for complex sensor logic
4. Update config.h documentation
5. Submit pull request with test results

## 📄 License

[Add your license here]

## 👨‍💻 Author & Support

For hardware support or integration questions, please open an issue or contact:
- [Your GitHub/Email]

## 🔗 Related Projects

- [Wild Guard Mobile App](../chanya%20app) - Mobile application
- [GModel](../GModel) - Gunshot detection ML model
- [Wild Guard Admin](../Wild%20Guard%20AI%20-%20ADMIN) - Admin dashboard
