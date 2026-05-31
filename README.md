# 🚨 RoadSoS — Emergency Road Safety App

> **IIT Madras Road Safety Hackathon 2026** | CoERS, RBC Labs  
> *Because every second counts on the road.*

---

## 📋 Overview

**RoadSoS** is an offline-first emergency response application designed to save lives during road accidents. It provides instant access to nearby emergency services, one-tap SOS broadcasting with GPS coordinates, step-by-step accident response guides, and critical medical profile sharing — all without requiring an internet connection.

### 🏆 Key Differentiators

| Feature | Description |
|---------|-------------|
| **100% Offline-First** | Pre-seeded SQLite database with 500+ emergency services. Works in zero-connectivity zones. |
| **10-Second SOS Countdown** | Cancelable broadcast with automatic SMS fallback when internet is unavailable. |
| **Multi-Country Support** | Region-aware emergency numbers (112 India, 911 US, 999 UK, etc.) with auto-detection. |
| **Medical Profile** | Blood type, allergies, medications, and conditions shared instantly with responders. |
| **Privacy by Design** | All data stored locally on-device. No cloud accounts required. |

---

## 🏗️ Architecture

```
lib/
├── main.dart                     # App entry point (Hive init, providers)
├── app.dart                      # MaterialApp with GoRouter
├── app_shell.dart                # Bottom navigation shell
│
├── core/
│   ├── constants/                # Emergency numbers, app constants
│   ├── database/                 # SQLite (local_database), Hive (hive_boxes)
│   ├── router/                   # GoRouter configuration
│   ├── services/                 # Location, SMS, Call, Connectivity, Permissions
│   ├── theme/                    # Material 3 design system
│   └── widgets/                  # Reusable UI components
│
├── data/
│   ├── datasources/              # Local data access layer
│   └── repositories/             # Business logic layer
│
└── features/
    ├── splash/                   # Animated cinematic splash screen
    ├── onboarding/               # 3-page feature introduction
    ├── home/                     # Dashboard with SOS button + quick actions
    ├── sos/                      # SOS countdown + active broadcast screen
    ├── search/                   # Service search, map view, detail screens
    ├── guide/                    # Accident checklists + first aid manuals
    └── profile/                  # Medical info, emergency contacts, settings
```

### Tech Stack

| Layer | Technology |
|-------|-----------|
| **Framework** | Flutter 3.33+ (Dart) |
| **State Management** | Riverpod 2.x |
| **Navigation** | GoRouter 14.x |
| **Local Database** | SQLite via `sqflite` + Hive |
| **Maps** | `flutter_map` (OpenStreetMap — no API key required) |
| **Location** | `geolocator` + `geocoding` |
| **Permissions** | `permission_handler` |
| **SMS** | `telephony` (Android native) |
| **Typography** | Google Fonts (Inter) |

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK 3.33+
- Android SDK 36+
- JDK 17+ (OpenJDK recommended)
- Physical Android device or emulator (API 21+)

### Setup

```bash
# Clone the repository
git clone https://github.com/your-team/road-sos.git
cd road-sos

# Install dependencies
flutter pub get

# Run static analysis
flutter analyze

# Launch on connected device
flutter run

# Build release APK
flutter build apk --release
```

The release APK will be at:  
`build/app/outputs/flutter-apk/app-release.apk`

---

## 📱 App Screens

### 1. Splash Screen
Cinematic animated entrance with pulsing emergency beacon effect and app branding.

### 2. Onboarding (3 pages)
- Emergency Services Locator
- One-Tap SOS Broadcast  
- 100% Offline Resilience

### 3. Profile Setup
One-time setup capturing name, phone, blood type, allergies, medical conditions, and primary emergency contact. All data stored locally.

### 4. Home Dashboard
- **Giant SOS Button** — Pulsating red beacon with countdown trigger
- **Quick Actions Grid** — Hospitals, Police, Ambulance, Towing, Puncture, Showrooms
- **Location Header** — Real-time GPS address display
- **Offline Banner** — Automatic connectivity status indicator

### 5. SOS Active Screen
- 10-second cancelable countdown with haptic feedback
- Auto-broadcasts SMS with GPS coordinates to all saved contacts
- Displays active alert status with responder ETA
- Syncs alerts to cloud when connectivity is restored

### 6. Search & Map
- Distance-based search for emergency services sorted by proximity
- OpenStreetMap integration with service markers
- Detailed service cards with phone, address, facilities, and ratings
- One-tap call functionality

### 7. Accident Guide
- Step-by-step accident response checklists
- First aid reference manuals
- Legal documentation guidance

### 8. Profile & Settings
- Medical profile management
- Emergency contact CRUD (3-10 contacts)
- Bookmark favorite services
- App settings

---

## 🔐 Permissions

| Permission | Purpose |
|-----------|---------|
| `ACCESS_FINE_LOCATION` | GPS coordinates for SOS and nearby search |
| `ACCESS_COARSE_LOCATION` | Approximate location fallback |
| `ACCESS_BACKGROUND_LOCATION` | Continuous SOS tracking |
| `SEND_SMS` | SMS fallback for SOS when offline |
| `READ_PHONE_STATE` | Emergency call initiation |
| `CALL_PHONE` | Direct-dial emergency numbers |
| `CAMERA` | Accident scene documentation |
| `READ_CONTACTS` | Import emergency contacts |
| `INTERNET` | Cloud sync when available |
| `VIBRATE` | SOS haptic feedback |

---

## 🗂️ Offline Data Architecture

```
┌─────────────────┐     ┌──────────────┐
│   Hive Boxes    │     │   SQLite DB  │
│                 │     │              │
│ • User Profile  │     │ • Services   │
│ • Medical Info  │     │ • Bookmarks  │
│ • Contacts      │     │ • SOS Queue  │
│ • Settings      │     │ • Search     │
│ • Onboarding    │     │   History    │
└─────────────────┘     └──────────────┘
         │                      │
         └──────────┬───────────┘
                    │
           ┌────────▼─────────┐
           │   Sync Manager   │
           │                  │
           │ Queues SOS alerts │
           │ offline, syncs   │
           │ when connected   │
           └──────────────────┘
```

---

## 🧪 Testing

```bash
# Static analysis
flutter analyze

# Unit tests
flutter test

# Build verification
flutter build apk --debug
```

---

## 👥 Team

Built for the **Road Safety Hackathon 2026** organized by:
- **CoERS** (Centre of Excellence in Road Safety)
- **RBC Labs**, IIT Madras

---

## 📄 License

This project is developed for the IIT Madras Road Safety Hackathon 2026.  
All rights reserved by the respective team members.

---

<p align="center">
  <strong>🚨 RoadSoS — Every Second Counts 🚨</strong>
</p>
