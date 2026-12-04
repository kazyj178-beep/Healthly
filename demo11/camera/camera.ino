#include <Wire.h>
#include "SparkFun_ADXL345.h"
#include "DHT.h"
#include <PulseSensorPlayground.h>

// ===== DHT11 =====
#define DHTPIN 14
#define DHTTYPE DHT11
DHT dht(DHTPIN, DHTTYPE);

// ===== ADXL345 =====
ADXL345 adxl = ADXL345();

// ===== PULSE SENSOR =====
#define PULSE_PIN 4
PulseSensorPlayground pulseSensor;

// ===== Smoothing & history =====
const int BPM_SAMPLES = 8;
int bpmHistory[BPM_SAMPLES] = {0};
int bpmIndex = 0;
const int HRV_SAMPLES = 10;
int bpmIntervals[HRV_SAMPLES] = {0};
int intervalIndex = 0;
unsigned long lastBeatTime = 0;

// ===== Alerts =====
const int ALERT_COUNT_THRESHOLD = 3;
int alertCounter = 0;

// ===== Fall / Activity / Posture =====
float FALL_THRESHOLD = 1.3; // realistic g-threshold
int FALL_TIME_MS = 150;
unsigned long fallStart = 0;

// ===== Temperature =====
float TEMP_THRESHOLD = 37.5;

// ===== Functions =====
float smoothBPM() {
  int sum=0, count=0;
  for(int i=0;i<BPM_SAMPLES;i++) if(bpmHistory[i]>0){ sum+=bpmHistory[i]; count++; }
  return count ? sum/(float)count : 0;
}

float calcHRV() {
  int sum=0, count=0;
  for(int i=0;i<HRV_SAMPLES;i++) if(bpmIntervals[i]>0){ sum+=bpmIntervals[i]; count++; }
  if(count<2) return 0;
  float mean = sum/(float)count;
  float sqDiff=0;
  for(int i=0;i<HRV_SAMPLES;i++) if(bpmIntervals[i]>0) sqDiff += (bpmIntervals[i]-mean)*(bpmIntervals[i]-mean);
  return sqrt(sqDiff/(count-1));
}

void setup() {
  Serial.begin(115200);
  dht.begin();
  Wire.begin(15,13);
  adxl.powerOn();
  adxl.setRangeSetting(2); // 2g range
  pulseSensor.analogInput(PULSE_PIN);
  pulseSensor.setThreshold(550);
  if(!pulseSensor.begin()) Serial.println("Pulse sensor not detected!");
}

void loop() {
  // ===== TEMP =====
  float temp = dht.readTemperature();
  bool temp_alert = temp > TEMP_THRESHOLD;

  // ===== ACCEL =====
  int x,y,z;
  adxl.readAccel(&x,&y,&z);
  float gx=x/256.0, gy=y/256.0, gz=z/256.0;
  float totalG = sqrt(gx*gx+gy*gy+gz*gz);
  float activity_index = totalG*100; // scaled

  // ===== POSTURE / FALL =====
  bool fall_alert=false;
  bool posture_alert=false; // detect abnormal tilt
  if(totalG>FALL_THRESHOLD){
    if(!fallStart) fallStart=millis();
    if(millis()-fallStart>FALL_TIME_MS) fall_alert=true;
  } else fallStart=0;
  if(gx>1.0 || gy>1.0) posture_alert=true; // simple posture check

  // ===== PULSE / BPM =====
  int bpmRaw = pulseSensor.getBeatsPerMinute();
  bpmHistory[bpmIndex] = bpmRaw;
  bpmIndex = (bpmIndex+1)%BPM_SAMPLES;

  unsigned long now = millis();
  if(pulseSensor.sawStartOfBeat()){
    int interval = now-lastBeatTime;
    if(interval>0){ bpmIntervals[intervalIndex]=interval; intervalIndex=(intervalIndex+1)%HRV_SAMPLES; }
    lastBeatTime = now;
  }

  float bpm = smoothBPM();
  float hrv = calcHRV();
  float stress_index = hrv ? 100.0/hrv : 0;

  // BPM Alert (arrhythmia / extremes)
  bool bpm_alert=false;
  if(bpm>120 || bpm<50){ alertCounter++; if(alertCounter>=ALERT_COUNT_THRESHOLD) bpm_alert=true; }
  else alertCounter=0;

  // ===== Wellness Score =====
  float wellness=0.4*(bpm>=50 && bpm<=120?1:0)*100
                +0.2*(activity_index<50?1:0)*100
                +0.2*(stress_index<50?1:0)*100
                +0.1*(temp<=37.5?1:0)*100
                +0.1*(posture_alert?0:1)*100;

  // ===== JSON Output =====
  Serial.print("{\"temp\":"); Serial.print(temp);
  Serial.print(",\"temp_alert\":"); Serial.print(temp_alert?"true":"false");
  Serial.print(",\"bpm\":"); Serial.print(bpm);
  Serial.print(",\"bpm_alert\":"); Serial.print(bpm_alert?"true":"false");
  Serial.print(",\"hrv\":"); Serial.print(hrv);
  Serial.print(",\"stress_index\":"); Serial.print(stress_index);
  Serial.print(",\"activity_index\":"); Serial.print(activity_index);
  Serial.print(",\"fall_alert\":"); Serial.print(fall_alert?"true":"false");
  Serial.print(",\"posture_alert\":"); Serial.print(posture_alert?"true":"false");
  Serial.print(",\"wellness_score\":"); Serial.print(wellness);
  Serial.println("}");

  delay(300);  

}
