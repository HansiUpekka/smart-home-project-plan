# SETUP.md — Complete Setup Guide

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) ≥ 3.0
- [Node.js](https://nodejs.org) ≥ 20 (for Cloud Functions)
- [Firebase CLI](https://firebase.google.com/docs/cli): `npm install -g firebase-tools`
- A Google account

---

## Step 1 — Create Firebase Project

1. Go to [https://console.firebase.google.com](https://console.firebase.google.com)
2. Click **Add project**, name it `smart-home-app` (or anything you like)
3. Disable Google Analytics (optional for this project) → **Create project**

---

## Step 2 — Enable Firebase Services

### Realtime Database
1. In the Firebase console, go to **Build → Realtime Database**
2. Click **Create database**
3. Choose a region (e.g., `us-central1`)
4. Start in **test mode** (allows read/write for demo) → **Enable**

### Cloud Functions
1. Go to **Build → Functions**
2. Click **Get started** and follow prompts
3. You may need to upgrade to the **Blaze (pay-as-you-go)** plan — Functions require billing to be enabled. The free tier is sufficient for this project.

---

## Step 3 — Get Firebase Config Values

### For the Flutter App (Android)
1. In Firebase Console → **Project Settings** (gear icon)
2. Under **Your apps**, click **Add app → Android**
3. Register package name: `com.smarthome.app`
4. Download `google-services.json`
5. Place it in `mobile/android/app/google-services.json`
6. Also copy the values into `mobile/lib/firebase_options.dart`:

```dart
static const FirebaseOptions android = FirebaseOptions(
  apiKey: 'YOUR_ANDROID_API_KEY',        // ← from google-services.json
  appId: '1:XXXXXXX:android:XXXXXXX',    // ← mobilesdk_app_id
  messagingSenderId: 'XXXXXXXXXX',       // ← project_number
  projectId: 'your-project-id',          // ← project_id
  databaseURL: 'https://your-project-id-default-rtdb.firebaseio.com',
  storageBucket: 'your-project-id.appspot.com',
);
```

### For the Web Simulator
1. In Firebase Console → **Project Settings → Your apps**
2. Click **Add app → Web (</> icon)**
3. Register app name: `simulator`
4. Copy the config object and paste into `simulator/app.js`:

```js
const firebaseConfig = {
  apiKey:            "...",
  authDomain:        "your-project-id.firebaseapp.com",
  databaseURL:       "https://your-project-id-default-rtdb.firebaseio.com",
  projectId:         "your-project-id",
  storageBucket:     "your-project-id.appspot.com",
  messagingSenderId: "...",
  appId:             "...",
};
```

---

## Step 4 — Add Floor Plan Images

1. Copy the two generated floor plan images into the assets directory:
   - `mobile/assets/floor_plans/ground_floor.png`
   - `mobile/assets/floor_plans/upper_floor.png`

   (You can use any simple floor plan images — the app will display them as the map background)

---

## Step 5 — Run the Flutter App

```bash
cd mobile
flutter pub get
flutter run
```

To build the release APK:
```bash
flutter build apk --release
# APK will be at: build/outputs/flutter-apk/app-release.apk
```

---

## Step 6 — Deploy Cloud Functions

```bash
cd functions
npm install
cd ..
firebase login
firebase use YOUR_PROJECT_ID
firebase deploy --only functions
```

---

## Step 7 — Deploy Web Simulator

```bash
firebase deploy --only hosting
```

The simulator will be live at: `https://YOUR_PROJECT_ID.web.app`

---

## Step 8 — Verify the System

1. Open the Flutter app and tap a device to toggle it ON
2. Open the Web Simulator URL — the device should show as ON within ~1 second
3. Toggle a device in the simulator — the app should update without refresh
4. Turn ON an iron device — wait for the `max_on_duration` — it should auto-cut

---

## Database Rules (for development)

The `firebase.json` sets open read/write rules. **Before production**, tighten these:

```json
{
  "rules": {
    ".read": "auth != null",
    ".write": "auth != null"
  }
}
```

---

## Troubleshooting

| Issue | Fix |
|---|---|
| `google-services.json not found` | Place file at `mobile/android/app/google-services.json` |
| Firebase Database not working | Check `databaseURL` in firebase_options.dart includes `-default-rtdb` |
| Cloud Functions not deploying | Upgrade Firebase project to Blaze plan |
| Simulator shows "Connecting…" | Check the `firebaseConfig` in `simulator/app.js` |
| Flutter build fails | Run `flutter pub get` and check `pubspec.yaml` dependencies |
