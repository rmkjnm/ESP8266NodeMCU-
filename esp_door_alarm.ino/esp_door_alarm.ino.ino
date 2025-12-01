// esp_door_alarm.ino
const int sensorPin = A0;
const int ledPin = LED_BUILTIN; // active LOW on NodeMCU

int threshold = 507;      // suggested by your calibration
int hysteresis = 18;      // safe hysteresis window
int stableRequired = 3;   // number of consecutive checks required to confirm

// Averaging params (reduces jitter)
const int samplesPerRead = 25;
const int sampleDelay = 4;     // ms between samples
const int readInterval = 150;  // ms between evaluations

int stableCount = 0;
bool doorOpen = false;    // current confirmed state

void setup() {
  Serial.begin(115200);
  pinMode(ledPin, OUTPUT);
  digitalWrite(ledPin, HIGH); // LED OFF (active LOW)
  Serial.println("=== Door Alarm (running) ===");
  Serial.print("Threshold: "); Serial.println(threshold);
  Serial.print("Hysteresis: "); Serial.println(hysteresis);
  Serial.print("Stable req: "); Serial.println(stableRequired);
  delay(200);
}

// average several ADC samples to reduce noise
int readAverage() {
  long sum = 0;
  for (int i = 0; i < samplesPerRead; i++) {
    sum += analogRead(sensorPin);
    delay(sampleDelay);
  }
  return (int)(sum / samplesPerRead);
}

void loop() {
  int val = readAverage();

  // Determine desired state using hysteresis
  bool wantOpen;
  if (val > threshold + hysteresis) {
    wantOpen = true;   // confidently OPEN
  } else if (val < threshold - hysteresis) {
    wantOpen = false;  // confidently CLOSED
  } else {
    // inside hysteresis band: keep current suspected state
    wantOpen = doorOpen;
  }

  if (wantOpen == doorOpen) {
    stableCount = 0;
  } else {
    stableCount++;
    if (stableCount >= stableRequired) {
      doorOpen = wantOpen;
      stableCount = 0;
      if (doorOpen) {
        Serial.print("=== DOOR OPEN  (val=");
        Serial.print(val);
        Serial.println(") ===");
        digitalWrite(ledPin, LOW); // LED ON (active LOW)
      } else {
        Serial.print("--- Door CLOSED (val=");
        Serial.print(val);
        Serial.println(") ---");
        digitalWrite(ledPin, HIGH); // LED OFF
      }
    }
  }

  static unsigned long lastPrint = 0;
  if (millis() - lastPrint > 3000) {
    Serial.print("val=");
    Serial.print(val);
    Serial.print("  state=");
    Serial.println(doorOpen ? "OPEN" : "CLOSED");
    lastPrint = millis();
  }

  delay(readInterval);
}
