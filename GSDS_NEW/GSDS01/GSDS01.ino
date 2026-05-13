#include <Arduino.h>
#include <TinyGPSPlus.h>
#include "driver/i2s.h"
#include <WiFi.h>
#include <WiFiClientSecure.h>

// =========================================================
//                USER SETTINGS (FILL THESE)
// =========================================================
const char* WIFI_SSID = "Dialog 4G 552";
const char* WIFI_PASS = "175165ED";

String BOT_TOKEN = "7648919351:AAEnR5MRmEntR6I6YNrE6yAQIzmA2NQ9Lzo";
String CHAT_ID   = "1437089310";

// Supabase (use ANON key, NOT service_role)
String SUPABASE_URL      = "https://asaeywzurvhawmytnzzj.supabase.co"; // no trailing slash
String SUPABASE_ANON_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImFzYWV5d3p1cnZoYXdteXRuenpqIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzEzMTY4NzUsImV4cCI6MjA4Njg5Mjg3NX0.KlysgtDncWRs5XF2_7TL-DIWyRvqXTqzSSkPHBW_YBI";
String SUPABASE_TABLE    = "device_events";

// Supabase Storage
String SUPABASE_AUDIO_BUCKET = "audio"; // bucket name you created

String DEVICE_ID = "GSDS_UNIT-001";

// intervals
const unsigned long UPLOAD_INTERVAL_MS = 10000;  // DB status row every 10s
const unsigned long TELEGRAM_COOLDOWN_MS = 10000;
const unsigned long EVENT_COOLDOWN_MS = 10000;

// audio recording
const int AUDIO_SAMPLE_RATE = 16000;
const int AUDIO_SECONDS = 2;               // record 2 sec on event
const int AUDIO_BITS = 16;                 // WAV 16-bit PCM
// =========================================================

WiFiClientSecure tgClient;

// -------------------- PINS --------------------
static const int PIR_PIN = 10;

// GPS
static const int GPS_RX_PIN = 4;
static const int GPS_TX_PIN = 5;
static const uint32_t GPS_BAUD = 9600;

// INMP441 (I2S)
static const int I2S_BCLK = 17;
static const int I2S_LRCL = 18;
static const int I2S_DOUT = 16;

// LEDs
static const int LED_GPS_DATA = 6;
static const int LED_GPS_FIX  = 7;
static const int LED_LOW      = 8;
static const int LED_HIGH     = 9;
static const int LED_WIFI     = 11;
static const int LED_POWER    = 12;

// -------------------- GPS --------------------
TinyGPSPlus gps;
HardwareSerial GPSSerial(1);
unsigned long gpsLastCharMs = 0;
unsigned long lastGpsSeenMs = 0;

// -------------------- MIC / SOUND --------------------
static const i2s_port_t I2S_PORT = I2S_NUM_0;
static int32_t i2sBuf[256];
volatile uint32_t SOUND_THRESHOLD = 1200; // press + / - to tune
unsigned long lastI2SOkMs = 0;

// -------------------- HEALTH FLAGS --------------------
static bool wifiOK = false;
static bool gpsFixOK = false;
static bool telegramOK = true;
static unsigned long lastWiFiCheckMs = 0;

// -------------------- TIMERS --------------------
static unsigned long lastTelegramMs  = 0;
static unsigned long lastUploadMs    = 0;
static unsigned long lastEventMs     = 0;

// -------------------- LED HELPERS --------------------
void startupLedPattern() {
  digitalWrite(LED_POWER, HIGH);

  const int leds[] = {LED_GPS_DATA, LED_GPS_FIX, LED_LOW, LED_HIGH, LED_WIFI, LED_POWER};
  const int n = sizeof(leds) / sizeof(leds[0]);

  for (int i = 0; i < n; i++) digitalWrite(leds[i], LOW);
  digitalWrite(LED_POWER, HIGH);

  for (int i = 0; i < n; i++) {
    digitalWrite(leds[i], HIGH);
    delay(70);
    if (leds[i] != LED_POWER) digitalWrite(leds[i], LOW);
  }
  for (int i = n - 2; i >= 0; i--) {
    digitalWrite(leds[i], HIGH);
    delay(70);
    digitalWrite(leds[i], LOW);
  }

  for (int k = 0; k < 2; k++) {
    digitalWrite(LED_WIFI, HIGH);
    delay(120);
    digitalWrite(LED_WIFI, LOW);
    delay(120);
  }

  digitalWrite(LED_POWER, HIGH);
}

// -------------------- WIFI --------------------
void connectWiFi() {
  WiFi.mode(WIFI_STA);
  WiFi.begin(WIFI_SSID, WIFI_PASS);

  Serial.print("WiFi connecting");
  unsigned long t0 = millis();
  bool ledState = false;

  while (WiFi.status() != WL_CONNECTED && millis() - t0 < 15000) {
    delay(250);
    Serial.print(".");
    ledState = !ledState;
    digitalWrite(LED_WIFI, ledState ? HIGH : LOW);
  }
  Serial.println();

  wifiOK = (WiFi.status() == WL_CONNECTED);
  if (wifiOK) {
    digitalWrite(LED_WIFI, HIGH);
    Serial.print("WiFi OK: ");
    Serial.println(WiFi.localIP());
  } else {
    digitalWrite(LED_WIFI, LOW);
    Serial.println("WiFi FAILED (Telegram + Supabase won't work).");
  }
}

void updateWiFiStatus() {
  if (millis() - lastWiFiCheckMs < 2000) return;
  lastWiFiCheckMs = millis();
  wifiOK = (WiFi.status() == WL_CONNECTED);
  digitalWrite(LED_WIFI, wifiOK ? HIGH : LOW);
}

// -------------------- I2S --------------------
void setupI2S() {
  i2s_config_t i2s_config = {
    .mode = (i2s_mode_t)(I2S_MODE_MASTER | I2S_MODE_RX),
    .sample_rate = AUDIO_SAMPLE_RATE,
    .bits_per_sample = I2S_BITS_PER_SAMPLE_32BIT,
    .channel_format = I2S_CHANNEL_FMT_ONLY_LEFT, // if no sound, try ONLY_RIGHT
    .communication_format = I2S_COMM_FORMAT_I2S,
    .intr_alloc_flags = ESP_INTR_FLAG_LEVEL1,
    .dma_buf_count = 6,
    .dma_buf_len = 256,
    .use_apll = false,
    .tx_desc_auto_clear = false,
    .fixed_mclk = 0
  };

  i2s_pin_config_t pin_config = {
    .bck_io_num = I2S_BCLK,
    .ws_io_num = I2S_LRCL,
    .data_out_num = I2S_PIN_NO_CHANGE,
    .data_in_num = I2S_DOUT
  };

  i2s_driver_install(I2S_PORT, &i2s_config, 0, NULL);
  i2s_set_pin(I2S_PORT, &pin_config);
  i2s_zero_dma_buffer(I2S_PORT);
}

uint32_t computeSoundLevel(const int32_t *samples, int n) {
  uint64_t sumAbs = 0;
  for (int i = 0; i < n; i++) {
    int32_t s = samples[i] >> 8;
    if (s < 0) s = -s;
    sumAbs += (uint32_t)s;
  }
  uint32_t meanAbs = (uint32_t)(sumAbs / (uint64_t)n);
  return meanAbs >> 8;
}

bool readSound(uint32_t &levelOut, bool &isHighOut) {
  size_t bytesRead = 0;
  esp_err_t err = i2s_read(I2S_PORT, i2sBuf, sizeof(i2sBuf), &bytesRead, 30 / portTICK_PERIOD_MS);
  if (err != ESP_OK || bytesRead == 0) return false;

  lastI2SOkMs = millis();

  int samplesRead = bytesRead / sizeof(int32_t);
  uint32_t level = computeSoundLevel(i2sBuf, samplesRead);
  bool isHigh = (level >= SOUND_THRESHOLD);

  digitalWrite(LED_HIGH, isHigh ? HIGH : LOW);
  digitalWrite(LED_LOW,  isHigh ? LOW  : HIGH);

  levelOut = level;
  isHighOut = isHigh;
  return true;
}

// -------------------- GPS --------------------
void serviceGPS() {
  bool sawChar = false;

  while (GPSSerial.available()) {
    char c = (char)GPSSerial.read();
    gps.encode(c);
    sawChar = true;
  }

  if (sawChar) {
    gpsLastCharMs = millis();
    lastGpsSeenMs = gpsLastCharMs;
    digitalWrite(LED_GPS_DATA, HIGH);
  }
  if (millis() - gpsLastCharMs > 30) digitalWrite(LED_GPS_DATA, LOW);

  gpsFixOK = gps.location.isValid();
  digitalWrite(LED_GPS_FIX, gpsFixOK ? HIGH : LOW);
}

// -------------------- Telegram --------------------
String urlEncode(const String &s) {
  String out;
  for (int i = 0; i < (int)s.length(); i++) {
    char c = s[i];
    if (isalnum((unsigned char)c) || c=='-' || c=='_' || c=='.' || c=='~') out += c;
    else if (c == ' ') out += "%20";
    else {
      char buf[4];
      sprintf(buf, "%%%02X", (unsigned char)c);
      out += buf;
    }
  }
  return out;
}

bool sendTelegramMessage(const String &text) {
  if (WiFi.status() != WL_CONNECTED) return false;

  tgClient.setInsecure();
  String host = "api.telegram.org";
  String url = "/bot" + BOT_TOKEN + "/sendMessage?chat_id=" + CHAT_ID + "&text=" + urlEncode(text);

  if (!tgClient.connect(host.c_str(), 443)) return false;

  tgClient.print(String("GET ") + url + " HTTP/1.1\r\n" +
                 "Host: " + host + "\r\n" +
                 "Connection: close\r\n\r\n");

  bool ok = false;
  unsigned long start = millis();
  while (tgClient.connected() && millis() - start < 5000) {
    String line = tgClient.readStringUntil('\n');
    if (line.indexOf("200 OK") >= 0) ok = true;
    if (line == "\r") break;
  }
  tgClient.stop();
  return ok;
}

// -------------------- SUPABASE: host/path helpers --------------------
String supabaseHostFromUrl() {
  String host = SUPABASE_URL;
  host.replace("https://", "");
  host.replace("http://", "");
  return host;
}

// -------------------- SUPABASE: DB insert (PostgREST) --------------------
bool supabaseInsertJSON(const String &jsonBody) {
  if (WiFi.status() != WL_CONNECTED) return false;

  WiFiClientSecure client;
  client.setInsecure();

  String host = supabaseHostFromUrl();
  String path = "/rest/v1/" + SUPABASE_TABLE;

  if (!client.connect(host.c_str(), 443)) return false;

  String req =
    String("POST ") + path + " HTTP/1.1\r\n" +
    "Host: " + host + "\r\n" +
    "apikey: " + SUPABASE_ANON_KEY + "\r\n" +
    "Authorization: Bearer " + SUPABASE_ANON_KEY + "\r\n" +
    "Content-Type: application/json\r\n" +
    "Prefer: return=minimal\r\n" +
    "Connection: close\r\n" +
    "Content-Length: " + String(jsonBody.length()) + "\r\n\r\n" +
    jsonBody;

  client.print(req);

  bool ok = false;
  unsigned long start = millis();
  while (client.connected() && millis() - start < 8000) {
    String line = client.readStringUntil('\n');
    if (line.startsWith("HTTP/1.1 201") || line.startsWith("HTTP/1.1 200")) ok = true;
    if (line == "\r") break;
  }
  client.stop();
  return ok;
}

// -------------------- SUPABASE: Storage upload (raw binary) --------------------
// Uses: POST /storage/v1/object/<bucket>/<path> :contentReference[oaicite:3]{index=3}
bool supabaseStorageUpload(const String &bucket, const String &objectPath,
                           const uint8_t *data, size_t len,
                           const String &contentType) {
  if (WiFi.status() != WL_CONNECTED) return false;

  WiFiClientSecure client;
  client.setInsecure();

  String host = supabaseHostFromUrl();
  String path = "/storage/v1/object/" + bucket + "/" + objectPath;

  if (!client.connect(host.c_str(), 443)) return false;

  String headers =
    String("POST ") + path + " HTTP/1.1\r\n" +
    "Host: " + host + "\r\n" +
    "apikey: " + SUPABASE_ANON_KEY + "\r\n" +
    "Authorization: Bearer " + SUPABASE_ANON_KEY + "\r\n" +
    "Content-Type: " + contentType + "\r\n" +
    "Connection: close\r\n" +
    "Content-Length: " + String(len) + "\r\n\r\n";

  client.print(headers);

  // stream body
  const size_t CHUNK = 1024;
  size_t sent = 0;
  while (sent < len) {
    size_t n = (len - sent > CHUNK) ? CHUNK : (len - sent);
    client.write(data + sent, n);
    sent += n;
  }

  bool ok = false;
  unsigned long start = millis();
  while (client.connected() && millis() - start < 10000) {
    String line = client.readStringUntil('\n');
    // Storage often returns 200 or 201 on success; treat both as OK.
    if (line.startsWith("HTTP/1.1 200") || line.startsWith("HTTP/1.1 201")) ok = true;
    if (line == "\r") break;
  }
  client.stop();
  return ok;
}

// -------------------- WAV helpers --------------------
static void writeLE16(uint8_t *p, uint16_t v) {
  p[0] = (uint8_t)(v & 0xFF);
  p[1] = (uint8_t)((v >> 8) & 0xFF);
}
static void writeLE32(uint8_t *p, uint32_t v) {
  p[0] = (uint8_t)(v & 0xFF);
  p[1] = (uint8_t)((v >> 8) & 0xFF);
  p[2] = (uint8_t)((v >> 16) & 0xFF);
  p[3] = (uint8_t)((v >> 24) & 0xFF);
}

// Build a standard PCM WAV header (44 bytes)
void buildWavHeader(uint8_t *hdr, uint32_t sampleRate, uint16_t bitsPerSample,
                    uint16_t channels, uint32_t dataBytes) {
  // RIFF
  hdr[0]='R'; hdr[1]='I'; hdr[2]='F'; hdr[3]='F';
  writeLE32(hdr + 4, 36 + dataBytes);
  hdr[8]='W'; hdr[9]='A'; hdr[10]='V'; hdr[11]='E';

  // fmt
  hdr[12]='f'; hdr[13]='m'; hdr[14]='t'; hdr[15]=' ';
  writeLE32(hdr + 16, 16);          // PCM chunk size
  writeLE16(hdr + 20, 1);           // PCM format
  writeLE16(hdr + 22, channels);
  writeLE32(hdr + 24, sampleRate);

  uint32_t byteRate = sampleRate * channels * (bitsPerSample / 8);
  uint16_t blockAlign = channels * (bitsPerSample / 8);

  writeLE32(hdr + 28, byteRate);
  writeLE16(hdr + 32, blockAlign);
  writeLE16(hdr + 34, bitsPerSample);

  // data
  hdr[36]='d'; hdr[37]='a'; hdr[38]='t'; hdr[39]='a';
  writeLE32(hdr + 40, dataBytes);
}

// Record AUDIO_SECONDS seconds into a WAV buffer in RAM.
// Returns true on success. Caller must free(*outBuf).
bool recordWavClip(uint8_t **outBuf, size_t *outLen) {
  const uint32_t samples = (uint32_t)AUDIO_SAMPLE_RATE * (uint32_t)AUDIO_SECONDS;
  const uint32_t dataBytes = samples * 2; // 16-bit mono
  const size_t totalBytes = 44 + dataBytes;

  uint8_t *buf = (uint8_t*)malloc(totalBytes);
  if (!buf) return false;

  buildWavHeader(buf, AUDIO_SAMPLE_RATE, AUDIO_BITS, 1, dataBytes);

  // read samples and convert 32-bit I2S -> 16-bit PCM
  uint32_t written = 0;
  while (written < samples) {
    size_t bytesRead = 0;
    esp_err_t err = i2s_read(I2S_PORT, i2sBuf, sizeof(i2sBuf), &bytesRead, 200 / portTICK_PERIOD_MS);
    if (err != ESP_OK || bytesRead == 0) {
      free(buf);
      return false;
    }

    lastI2SOkMs = millis();

    int n32 = bytesRead / sizeof(int32_t);
    for (int i = 0; i < n32 && written < samples; i++) {
      int32_t s = i2sBuf[i];

      // INMP441 typically provides data in the top bits. Shift down.
      // Clamp to int16.
      int32_t v = s >> 14; // tune if needed (volume too low/high)
      if (v > 32767) v = 32767;
      if (v < -32768) v = -32768;

      uint16_t u = (uint16_t)(int16_t)v;
      size_t off = 44 + (written * 2);
      buf[off + 0] = (uint8_t)(u & 0xFF);
      buf[off + 1] = (uint8_t)((u >> 8) & 0xFF);
      written++;
    }
  }

  *outBuf = buf;
  *outLen = totalBytes;
  return true;
}

// -------------------- JSON for DB --------------------
String makeSupabaseJson(bool pirNow,
                        uint32_t soundLevel,
                        bool soundHigh,
                        bool gpsDataOK,
                        bool gpsValid,
                        double lat,
                        double lon,
                        bool micOK,
                        bool wifiOK_,
                        bool telegramOK_,
                        const String &audioPathOrNull) {
  String j = "{";
  j += "\"device_id\":\"" + DEVICE_ID + "\",";
  j += "\"pir\":" + String(pirNow ? "true" : "false") + ",";
  j += "\"sound_level\":" + String(soundLevel) + ",";
  j += "\"sound_high\":" + String(soundHigh ? "true" : "false") + ",";
  j += "\"gps_data_ok\":" + String(gpsDataOK ? "true" : "false") + ",";
  j += "\"gps_valid\":" + String(gpsValid ? "true" : "false") + ",";
  if (gpsValid) {
    j += "\"lat\":" + String(lat, 6) + ",";
    j += "\"lon\":" + String(lon, 6) + ",";
  } else {
    j += "\"lat\":null,";
    j += "\"lon\":null,";
  }
  j += "\"mic_ok\":" + String(micOK ? "true" : "false") + ",";
  j += "\"wifi_ok\":" + String(wifiOK_ ? "true" : "false") + ",";
  j += "\"telegram_ok\":" + String(telegramOK_ ? "true" : "false") + ",";

  if (audioPathOrNull.length() > 0) {
    j += "\"audio_path\":\"" + audioPathOrNull + "\"";
  } else {
    j += "\"audio_path\":null";
  }

  j += "}";
  return j;
}

// -------------------- STATUS PRINT --------------------
const char* yesno(bool v) { return v ? "ACTIVE" : "INACTIVE"; }

void printSystemStatus(uint32_t soundLevel, bool soundHigh, bool pirNow) {
  bool gpsDataOK_now = (millis() - lastGpsSeenMs) < 2000;
  bool micOK_now     = (millis() - lastI2SOkMs) < 2000;

  Serial.println("--------------------------------------------------");
  Serial.print("POWER      : "); Serial.println(yesno(true));
  Serial.print("WIFI       : "); Serial.println(yesno(wifiOK));
  Serial.print("TELEGRAM   : "); Serial.println(yesno(telegramOK));

  Serial.print("PIR SENSOR : ACTIVE | MOTION=");
  Serial.println(pirNow ? "ACTIVE" : "INACTIVE");

  Serial.print("MIC (I2S)  : "); Serial.print(yesno(micOK_now));
  Serial.print(" | LEVEL="); Serial.print(soundLevel);
  Serial.print(" | SOUND="); Serial.print(soundHigh ? "ACTIVE" : "INACTIVE");
  Serial.print(" | TH="); Serial.println(SOUND_THRESHOLD);

  Serial.print("GPS DATA   : "); Serial.println(yesno(gpsDataOK_now));
  Serial.print("GPS FIX    : "); Serial.print(yesno(gpsFixOK));
  Serial.print(" | SATS=");  Serial.print(gps.satellites.isValid() ? String(gps.satellites.value()) : "N/A");
  Serial.print(" | LAT=");   Serial.print(gps.location.isValid() ? String(gps.location.lat(), 6) : "N/A");
  Serial.print(" | LON=");   Serial.println(gps.location.isValid() ? String(gps.location.lng(), 6) : "N/A");

  if (!wifiOK) Serial.println("ERROR: WiFi not connected.");
  if (!micOK_now) Serial.println("ERROR: MIC/I2S not reading (check INMP441 wiring / I2S pins / channel).");
  if (!gpsDataOK_now) Serial.println("ERROR: GPS no data (check TX->RX pin, baud rate, power).");
  if (gpsDataOK_now && !gpsFixOK) Serial.println("WARN : GPS has data but no FIX yet (go outside, wait).");

  Serial.println("--------------------------------------------------");
}

// -------------------- SETUP --------------------
void setup() {
  pinMode(LED_LOW, OUTPUT);
  pinMode(LED_HIGH, OUTPUT);
  pinMode(LED_GPS_DATA, OUTPUT);
  pinMode(LED_GPS_FIX, OUTPUT);
  pinMode(LED_WIFI, OUTPUT);
  pinMode(LED_POWER, OUTPUT);

  pinMode(PIR_PIN, INPUT); // try INPUT_PULLDOWN if unstable

  Serial.begin(115200);
  delay(200);

  startupLedPattern();
  connectWiFi();

  GPSSerial.begin(GPS_BAUD, SERIAL_8N1, GPS_RX_PIN, GPS_TX_PIN);
  setupI2S();

  Serial.println("System: PIR + INMP441 + GPS + Telegram + Supabase + Audio Upload");
  Serial.println("Press '+' / '-' to adjust SOUND_THRESHOLD");
}

// -------------------- LOOP --------------------
void loop() {
  digitalWrite(LED_POWER, HIGH);
  updateWiFiStatus();

  // Threshold tuning
  while (Serial.available()) {
    char c = (char)Serial.read();
    if (c == '+') SOUND_THRESHOLD += 100;
    if (c == '-' && SOUND_THRESHOLD > 100) SOUND_THRESHOLD -= 100;
  }

  serviceGPS();
  bool pirNow = (digitalRead(PIR_PIN) == HIGH);

  static uint32_t soundLevel = 0;
  static bool soundHigh = false;
  readSound(soundLevel, soundHigh);

  bool gpsDataOK_now = (millis() - lastGpsSeenMs) < 2000;
  bool micOK_now     = (millis() - lastI2SOkMs) < 2000;
  bool gpsValid      = gps.location.isValid();
  double lat = gpsValid ? gps.location.lat() : 0.0;
  double lon = gpsValid ? gps.location.lng() : 0.0;

  // =========================================================
  // EVENT: PIR + SoundHigh -> record + upload audio + telegram
  // =========================================================
  String audioPath = ""; // set only if uploaded

  if (pirNow && soundHigh && (millis() - lastEventMs > EVENT_COOLDOWN_MS)) {
    lastEventMs = millis();

    // 1) Telegram (optional)
    if (millis() - lastTelegramMs > TELEGRAM_COOLDOWN_MS) {
      String latStr = gpsValid ? String(lat, 6) : "N/A";
      String lonStr = gpsValid ? String(lon, 6) : "N/A";
      String msg = "🚨 ALERT!\n"
             "Loud sound detected. Please check your system.\n\n"
             "Device ID: " + DEVICE_ID + "\n"
             "Location: " + latStr + ", " + lonStr;


      bool sent = sendTelegramMessage(msg);
      telegramOK = sent;

      Serial.print("EVENT -> Telegram ");
      Serial.println(sent ? "SENT" : "FAILED");
      lastTelegramMs = millis();
    }

    // 2) Record WAV clip (RAM)
    Serial.println("EVENT -> Recording audio...");
    uint8_t *wavBuf = nullptr;
    size_t wavLen = 0;

    bool recOK = recordWavClip(&wavBuf, &wavLen);
    if (!recOK) {
      Serial.println("EVENT -> Audio record FAILED");
    } else {
      // 3) Upload to Supabase Storage
      // Use unique filename to avoid overwrite
      // Example: esp32-001/1700000000.wav (millis-based)
      audioPath = DEVICE_ID + "/" + String((uint32_t)millis()) + ".wav";

      Serial.print("EVENT -> Uploading audio to Storage: ");
      Serial.println(audioPath);

      bool upOK = supabaseStorageUpload(SUPABASE_AUDIO_BUCKET, audioPath, wavBuf, wavLen, "audio/wav");
      Serial.print("EVENT -> Storage upload ");
      Serial.println(upOK ? "OK ✅" : "FAILED ❌");

      free(wavBuf);

      if (!upOK) {
        audioPath = ""; // don’t store a bad path
      }
    }

    // 4) Immediately write an event DB row (with audio_path if success)
    String jsonEvent = makeSupabaseJson(
      pirNow, soundLevel, soundHigh,
      gpsDataOK_now, gpsValid, lat, lon,
      micOK_now, wifiOK, telegramOK,
      audioPath
    );

    bool dbOK = supabaseInsertJSON(jsonEvent);
    Serial.print("EVENT -> DB insert ");
    Serial.println(dbOK ? "OK ✅" : "FAILED ❌");
  }

  // =========================================================
  // ALWAYS: upload status row every 10 seconds (no matter what)
  // =========================================================
  if (millis() - lastUploadMs >= UPLOAD_INTERVAL_MS) {
    lastUploadMs = millis();

    printSystemStatus(soundLevel, soundHigh, pirNow);

    String json = makeSupabaseJson(
      pirNow, soundLevel, soundHigh,
      gpsDataOK_now, gpsValid, lat, lon,
      micOK_now, wifiOK, telegramOK,
      "" // no audio on normal status row
    );

    bool up = supabaseInsertJSON(json);
    Serial.print("UPLOAD (10s) -> DB ");
    Serial.println(up ? "OK ✅" : "FAILED ❌");
  }

  delay(5);
}
