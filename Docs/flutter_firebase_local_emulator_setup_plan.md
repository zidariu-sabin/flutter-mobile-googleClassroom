# Flutter Firebase Local Emulator Setup Plan

## Goal

Run the existing Flutter app fully locally for manual testing, without creating a Firebase account and without adding payment details.

This setup uses:

- Firebase Local Emulator Suite
- A demo Firebase project ID: `demo-e-learningapp`
- Your Android emulator: `AVD36`

## Short Answer

Yes. This app can run locally against Firebase emulators only.

That is valid because Firebase supports demo project IDs for emulator usage, and the app can be initialized with local-only Firebase options instead of real project credentials.

Official references:

- https://firebase.google.com/docs/emulator-suite
- https://firebase.google.com/docs/emulator-suite/install_and_configure
- https://firebase.google.com/docs/emulator-suite/connect_auth
- https://firebase.google.com/docs/emulator-suite/connect_firestore
- https://firebase.google.com/docs/emulator-suite/connect_storage
- https://firebase.google.com/docs/flutter/setup

## Implementation Status

This repository now includes the local emulator setup:

- `Implementation/e_learningapp/lib/main.dart` now defaults to emulator mode
- `Implementation/e_learningapp/firebase.json` is present
- `Implementation/e_learningapp/.firebaserc` is present
- `Implementation/e_learningapp/.gitignore` ignores emulator cache/data directories
- `Implementation/e_learningapp/storage.rules` was adjusted to work with the Storage emulator parser

Current behavior:

- `USE_FIREBASE_EMULATORS=true` is the default
- The app initializes Firebase with local-only `FirebaseOptions`
- The app connects Auth, Firestore, and Storage to local emulators
- The default Android emulator host is `10.0.2.2`

To switch back to real Firebase later:

```bash
flutter run --dart-define=USE_FIREBASE_EMULATORS=false
```

## Current Project State

Relevant observations from the current codebase:

- The app no longer depends on real Firebase config by default
- The Firebase setup page is now only relevant when emulator mode is disabled and real config is still missing
- The app already has Firebase Auth, Firestore, and Storage packages installed
- The app already has `firestore.rules` and `storage.rules`
- The Android Gradle setup still avoids requiring `google-services.json` unless the file exists

Relevant files:

- `Implementation/e_learningapp/lib/main.dart`
- `Implementation/e_learningapp/lib/src/app.dart`
- `Implementation/e_learningapp/lib/src/firebase_options.dart`
- `Implementation/e_learningapp/lib/src/pages/firebase_setup_page.dart`
- `Implementation/e_learningapp/lib/src/services/firebase_auth_service.dart`
- `Implementation/e_learningapp/lib/src/services/firebase_profile_service.dart`
- `Implementation/e_learningapp/firestore.rules`
- `Implementation/e_learningapp/storage.rules`
- `Implementation/e_learningapp/firebase.json`
- `Implementation/e_learningapp/.firebaserc`

## Local Environment Check

Current machine status:

- `flutter` is installed: `3.41.2`
- `node` is installed: `v25.8.1`
- `java` default is `17.0.18`
- `java-26-openjdk` is also installed at `/usr/lib/jvm/java-26-openjdk`
- `firebase` CLI is not installed globally, but `npx firebase-tools@15.12.0` works

Important environment note:

- `firebase-tools` 15.12.0 rejects Java 17 for Firestore and Storage emulators
- Full local setup requires Java 21 or newer
- On this machine, you can satisfy that by exporting `JAVA_HOME=/usr/lib/jvm/java-26-openjdk`

## Verified Status

The setup was checked from this repository.

Verified working:

- `flutter analyze` passes after the implementation changes
- Auth emulator starts successfully with the demo project ID
- Full emulator startup for Auth + Firestore + Storage works when `JAVA_HOME` points to JDK 21+
- Emulator UI and local service ports are exposed as expected

Important limitation:

- With Java 17 as the active runtime, Firestore and Storage emulators will not start
- Auth-only emulator startup is not enough for end-to-end manual testing in this app

Why Auth-only is not enough:

- Registration creates the Firebase Auth user and then creates `users/{uid}` in Firestore
- Profile editing depends on Firestore and Storage
- Image upload depends on Storage

## Verified Commands

Auth-only verification:

```bash
cd /home/linux/Personal/Facultate/an4/sem2/Mobile_Computing/e-learningApp/Implementation/e_learningapp
timeout 120s npx -y firebase-tools@15.12.0 emulators:exec \
  --project demo-e-learningapp \
  --only auth \
  "echo auth-emulator-check"
```

Full-suite verification:

```bash
cd /home/linux/Personal/Facultate/an4/sem2/Mobile_Computing/e-learningApp/Implementation/e_learningapp
export JAVA_HOME=/usr/lib/jvm/java-26-openjdk
export PATH="$JAVA_HOME/bin:$PATH"
timeout 180s npx -y firebase-tools@15.12.0 emulators:exec \
  --project demo-e-learningapp \
  --only auth,firestore,storage \
  "echo full-emulator-check"
```

## Runtime Configuration

The app currently uses these emulator defaults:

- `USE_FIREBASE_EMULATORS=true`
- `FIREBASE_EMULATOR_PROJECT_ID=demo-e-learningapp`
- `FIREBASE_EMULATOR_HOST=10.0.2.2`
- `FIREBASE_AUTH_EMULATOR_PORT=9099`
- `FIREBASE_FIRESTORE_EMULATOR_PORT=8080`
- `FIREBASE_STORAGE_EMULATOR_PORT=9199`
- `FIREBASE_STORAGE_BUCKET=demo-e-learningapp.firebasestorage.app`

Why explicit local `FirebaseOptions` are used:

- The app relies on the default `FirebaseStorage.instance`
- The FlutterFire Storage package expects a default storage bucket
- Using explicit local `FirebaseOptions` is more reliable here than relying only on the `demoProjectId` shortcut

## Fresh Setup Plan

### 1. Use A JDK 21+ Runtime For Emulator Commands

On this machine:

```bash
export JAVA_HOME=/usr/lib/jvm/java-26-openjdk
export PATH="$JAVA_HOME/bin:$PATH"
java --version
```

Expected result:

- Java 21 or newer

If Java 17 stays active, Firestore and Storage emulator startup will fail.

### 2. Work From The Flutter App Directory

```bash
cd /home/linux/Personal/Facultate/an4/sem2/Mobile_Computing/e-learningApp/Implementation/e_learningapp
```

### 3. Emulator Config Files

These files are already present in the repository:

- `Implementation/e_learningapp/.firebaserc`
- `Implementation/e_learningapp/firebase.json`

Current `.firebaserc`:

```json
{
  "projects": {
    "default": "demo-e-learningapp"
  }
}
```

Current `firebase.json`:

```json
{
  "firestore": {
    "rules": "firestore.rules"
  },
  "storage": {
    "rules": "storage.rules"
  },
  "emulators": {
    "auth": {
      "port": 9099
    },
    "firestore": {
      "port": 8080
    },
    "storage": {
      "port": 9199
    },
    "ui": {
      "enabled": true,
      "port": 4000
    }
  }
}
```

Notes:

- This avoids the need to log into Firebase Console
- This avoids `firebase init` prompts entirely
- The existing rules files are already wired into the emulator config

### 4. Start The Emulators

Basic startup:

```bash
npx -y firebase-tools@15.12.0 emulators:start \
  --project demo-e-learningapp \
  --only auth,firestore,storage
```

Persistent startup:

```bash
mkdir -p .firebase-emulator-data
npx -y firebase-tools@15.12.0 emulators:start \
  --project demo-e-learningapp \
  --only auth,firestore,storage \
  --import=.firebase-emulator-data \
  --export-on-exit=.firebase-emulator-data
```

Why persistence matters:

- Without import/export, all emulator state disappears when you stop them
- With import/export, test users, Firestore documents, and uploaded profile pictures survive between sessions

### 5. Debugging And Visualization

Useful local endpoints:

- Emulator UI: `http://127.0.0.1:4000`
- Firestore emulator API: `127.0.0.1:8080`
- Auth emulator: `127.0.0.1:9099`
- Storage emulator: `127.0.0.1:9199`

What to inspect in Emulator UI:

- Auth tab for created users
- Firestore tab for `users/{uid}`
- Storage tab for `profile_pictures/{uid}.jpg`

### 6. Run The App On `AVD36`

With the emulators already running:

```bash
flutter run
```

Expected behavior:

- The app should no longer stop on `FirebaseSetupPage`
- Register should create an emulated Auth user
- Register should also create the `users/{uid}` Firestore document
- Login should work against local Auth
- Edit Profile should update Firestore locally
- Selecting an image should upload to the local Storage emulator

If you want to pass the values explicitly:

```bash
flutter run \
  --dart-define=USE_FIREBASE_EMULATORS=true \
  --dart-define=FIREBASE_EMULATOR_HOST=10.0.2.2 \
  --dart-define=FIREBASE_AUTH_EMULATOR_PORT=9099 \
  --dart-define=FIREBASE_FIRESTORE_EMULATOR_PORT=8080 \
  --dart-define=FIREBASE_STORAGE_EMULATOR_PORT=9199
```

### 7. Real Firebase Is Still Optional

For this emulator-only setup:

- Do not add a real `google-services.json`
- Do not create a real Firebase project
- Do not run `flutterfire configure`

If you later want live Firebase:

```bash
flutter run --dart-define=USE_FIREBASE_EMULATORS=false
```

At that point you will need:

- a real Firebase project
- Android app registration for `com.example.e_learningapp`
- real Firebase options
- optional `google-services.json`

## Manual Test Flow

Recommended order:

1. Export `JAVA_HOME` to JDK 21+
2. Start Firebase emulators
3. Launch the app on `AVD36`
4. Register a new email/password account
5. Confirm login redirects to the authenticated home screen
6. Open My Account and test password change
7. Open Edit Profile and save a description
8. Upload a profile image
9. Logout
10. Login again with the same account
11. Confirm profile data still appears
12. Check Emulator UI on the host machine

## AVD-Specific Notes

For Android emulator networking:

- The app already defaults to `10.0.2.2`
- `10.0.2.2` points from the Android emulator to the host machine
- The ports must match the ports in `firebase.json`

For Android emulator image picking:

- If the gallery is empty, drag a test image into the emulator window first
- Or use the emulator media tooling to add images before testing upload

## Common Failure Modes

### App still shows `FirebaseSetupPage`

Cause:

- Emulator mode was disabled and real Firebase config is still missing

Fix:

```bash
flutter run --dart-define=USE_FIREBASE_EMULATORS=true
```

Or configure real Firebase and run with:

```bash
flutter run --dart-define=USE_FIREBASE_EMULATORS=false
```

### Firestore or Storage emulators fail with a Java error

Cause:

- The Firebase CLI is running with Java 17 or older

Fix:

```bash
export JAVA_HOME=/usr/lib/jvm/java-26-openjdk
export PATH="$JAVA_HOME/bin:$PATH"
```

### Registration fails even though Auth emulator is running

Cause:

- The register flow also needs Firestore

Fix:

- Start the full suite: Auth + Firestore + Storage

### Storage throws a rules or bucket error

Cause:

- The storage bucket is missing from app config
- Or the Storage emulator rules file is invalid

Fix:

- Keep the explicit local `storageBucket`
- Keep the current `storage.rules` format that matches `/profile_pictures/{fileName}`

### Auth, Firestore, or Storage connect to the wrong host

Cause:

- Host override does not match the Android emulator networking model

Fix:

- Use `10.0.2.2`
- Or override `FIREBASE_EMULATOR_HOST` correctly

### Data disappears after stopping emulators

Cause:

- Emulators were started without import/export persistence

Fix:

- Start with `--import` and `--export-on-exit`

## Implemented File List

Implemented files:

- `Implementation/e_learningapp/lib/main.dart`
- `Implementation/e_learningapp/lib/src/pages/firebase_setup_page.dart`
- `Implementation/e_learningapp/firebase.json`
- `Implementation/e_learningapp/.firebaserc`
- `Implementation/e_learningapp/storage.rules`
- `Implementation/e_learningapp/.gitignore`

Related existing files:

- `Implementation/e_learningapp/lib/src/firebase_options.dart`
- `Implementation/e_learningapp/firestore.rules`
- `Implementation/e_learningapp/lib/src/services/firebase_auth_service.dart`
- `Implementation/e_learningapp/lib/src/services/firebase_profile_service.dart`

## Suggested Daily Workflow

1. Export `JAVA_HOME` to JDK 21+ if needed
2. Open a terminal in `Implementation/e_learningapp`
3. Start emulators
4. Run the Flutter app on `AVD36`
5. Test features manually
6. Inspect data in Emulator UI
7. Stop emulators and keep exported local state
