# HEALTHLY 🫀
### Because Every Heartbeat Matters.

**Healthly** is an IoT-based real-time health monitoring system designed to monitor patient health parameters using ESP32-based sensors, process sensor data through Python, and display health information through a Flutter Android application.

The system integrates embedded hardware, mobile application development, cloud database services and real-time notifications to provide a connected health monitoring experience.

---

## 🚀 Project Overview

Healthly aims to provide continuous monitoring of important health parameters and help caregivers stay informed through real-time alerts.

The system consists of three major components:

1. **ESP32 Hardware:** Collects sensor readings and detects specific health-related events.
2. **Python Backend:** Reads sensor data through serial communication, processes incoming JSON data and forwards it to Firebase.
3. **Flutter Mobile Application:** Provides the user interface for accessing health information, dashboards and patient records.

## 🏗️ System Architecture

```text
       ESP32 HARDWARE
             |
       Health Sensors
             |
      Serial Communication
          (USB)
             |
        PYTHON BACKEND
             |
      Firebase Admin SDK
             |
       FIREBASE CLOUD
        /          \
       /            \
Realtime Database   Cloud Messaging
       |                  |
       |              Notifications
       |
 FLUTTER ANDROID APP
       |
 Patient / Doctor / Nurse
       Dashboards
```

## 🛠️ Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Android application development |
| Dart | Mobile application programming |
| Python | Sensor data processing |
| ESP32 | Embedded hardware controller |
| Arduino IDE | ESP32 firmware development |
| Firebase Realtime Database | Real-time data storage |
| Firebase Cloud Messaging | Push notifications |
| Firebase Admin SDK | Backend Firebase integration |
| JSON | Sensor data communication |

## 🔬 Hardware Components

The project uses ESP32-based hardware with the following sensors:

- **DHT11:** Temperature monitoring.
- **ADXL345:** Accelerometer-based movement and fall detection.
- **Pulse Sensor:** Heart rate monitoring.

The ESP32 firmware collects sensor readings and communicates with the Python application through serial communication.

## 📱 Android Application

The Healthly mobile application is developed using Flutter.

### Application modules

- Splash screen
- User authentication
- OTP verification
- Password creation and login
- Patient dashboard
- Admin dashboard
- Historical health records
- Firebase integration

The application is designed around patient, doctor and nurse roles.

## 🐍 Python Backend

The Python application acts as the communication bridge between ESP32 hardware and Firebase.

### Main functionalities

- Serial communication using PySerial.
- Incoming JSON data parsing.
- Timestamp and patient information attachment.
- Uploading sensor readings to Firebase Realtime Database.
- Fall detection notifications.
- High-temperature notifications.
- Abnormal heart-rate notifications.
- Notification cooldown mechanism.

### Firebase Database Structure

```text
Firebase Realtime Database
│
├── esp32_data/
│   └── Sensor readings
│
└── device_tokens/
    └── Patient FCM tokens
```

### Communication Configuration

| Parameter | Configuration |
|---|---|
| Serial Port | COM4 (configurable) |
| Baud Rate | 115200 |
| Database | Firebase Realtime Database |
| Data Format | JSON |
| Notification Service | Firebase Cloud Messaging |

## 🔔 Alert System

Healthly implements notification handling for important monitoring events:

| Alert | Description |
|---|---|
| Fall Detection | Notification when a fall event is detected |
| Temperature Alert | Notification when temperature exceeds the configured threshold |
| Heart Rate Alert | Notification when heart rate is outside configured limits |

A cooldown mechanism helps prevent repeated notifications for the same alert type.

## 📂 Project Structure

```text
Healthly/
│
├── android/
├── assets/
├── ios/
├── lib/
│   ├── main.dart
│   ├── auth_page.dart
│   ├── login_password_page.dart
│   ├── create_password_page.dart
│   ├── otp_page.dart
│   ├── otp_sender.dart
│   ├── dashboard_page.dart
│   ├── AdminDashboardPage.dart
│   ├── OldRecordsPage.dart
│   └── splash.dart
│
├── test/
├── web/
├── windows/
│
├── .gitignore
├── pubspec.yaml
└── README.md
```

*The Flutter application is currently maintained in this repository. Python backend and ESP32 firmware are separate components of the overall Healthly project.*

## ⚙️ Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio
- Python 3
- Arduino IDE
- ESP32 development board
- Firebase project

### Run the Flutter Application

Clone the repository:

```bash
git clone https://github.com/kazyj178-beep/Healthly.git
```

Navigate to the project:

```bash
cd Healthly
```

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

### Python Backend Setup

Install the required dependencies:

```bash
pip install pyserial firebase-admin
```

Configure your Firebase service-account credentials locally and update the serial port and Firebase configuration in the Python script.

Run the backend:

```bash
python esp32_reader.py
```

**Note:** The Python backend and ESP32 firmware are maintained separately and are not currently included in this repository.

## 🔐 Security

- Firebase service-account credentials must never be committed to GitHub.
- Patient information and personal health records should be protected.
- Firebase database rules should restrict unauthorized access.
- FCM device tokens should be handled securely.
- Production deployments should use appropriate authentication and access controls.

## 🎯 Project Objectives

- Develop an IoT-based health monitoring system.
- Integrate embedded hardware with mobile applications.
- Enable real-time sensor data transmission.
- Implement cloud-based health data storage.
- Develop event-based push notifications.
- Provide a connected monitoring interface for healthcare users.

## 🔮 Future Improvements

- Cloud-based analytics and health trends.
- Improved sensor accuracy and validation.
- Enhanced fall detection algorithms.
- Additional wearable sensor integrations.
- Better patient data visualization.
- Expanded remote monitoring capabilities.

## 👨‍💻 Developer

**Kishankumar Shahaji Kadam**

BE Computer Science and Engineering Graduate

GitHub: [@kazyj178-beep](https://github.com/kazyj178-beep)

---

*Healthly is an educational and engineering project. It is not a certified medical device and should not be used as a substitute for professional medical diagnosis or emergency care.*

**HEALTHLY — Because Every Heartbeat Matters.**
