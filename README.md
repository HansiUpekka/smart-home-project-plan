# Smart Home Monitoring & Control System
## SCS 3311 Mini-Project

A full-stack IoT simulation system with a Flutter mobile app, Firebase backend, and a web-based hardware simulator.

---

## Project Structure

```
smart-home-project/
├── mobile/                        # Flutter Mobile Application
│   ├── lib/
│   │   ├── main.dart              # App entry point
│   │   ├── firebase_options.dart  # ⚠️ Fill in your Firebase config
│   │   ├── models/                # Data models (Floor, Device, Alert, UsageLog)
│   │   ├── providers/             # Riverpod providers (Firebase streams)
│   │   ├── screens/               # UI screens
│   │   ├── widgets/               # Reusable widgets & device tiles
│   │   └── theme/                 # Dark theme & colors
│   ├── assets/
│   │   └── floor_plans/           # Add floor_plan_1.png, floor_plan_2.png here
│   └── pubspec.yaml
│
├── functions/                     # Firebase Cloud Functions (Node.js)
│   ├── index.js                   # Iron cutoff, light scheduler, usage logger
│   └── package.json
│
├── simulator/                     # Web Hardware Simulator Dashboard
│   ├── index.html
│   ├── style.css
│   └── app.js                     # ⚠️ Fill in your Firebase config
│
├── firebase.json                  # Firebase hosting + functions config
└── .firebaserc                    # Firebase project ID
```

---

## Quick Start

See [SETUP.md](SETUP.md) for full step-by-step instructions.

### TL;DR
1. Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
2. Enable **Realtime Database** and **Cloud Functions**
3. Paste your config into `mobile/lib/firebase_options.dart` and `simulator/app.js`
4. Run `flutter run` from the `mobile/` directory
5. Deploy simulator: `firebase deploy --only hosting`
6. Deploy functions: `firebase deploy --only functions`

---

## Features

| Feature | Where |
|---|---|
| Multi-floor interactive grid | Floor Plan tab |
| Real-time device toggle (ON/OFF/ERROR/DISCONNECTED) | All screens |
| Outlet, Multi-Switch, Iron, Light, Camera tiles | Home + Floor Plan |
| Iron safety cutoff with countdown timer | Iron tile + Cloud Function |
| Light auto-schedule (time-based on/off) | Light tile |
| Security camera mock live feed | Camera tile |
| Usage logs + bar chart report | Reports tab |
| Push alerts for safety events | Alerts tab |
| Hardware Simulator (web) | `simulator/` → Firebase Hosting |

---

## Team Roles (suggested split)

| Member | Area |
|---|---|
| Member A | Flutter UI — screens, tiles, floor plan overlay, theme |
| Member B | Firebase — data model, providers, Cloud Functions |
| Member C | Web Simulator, technical documentation, APK build & deployment |
