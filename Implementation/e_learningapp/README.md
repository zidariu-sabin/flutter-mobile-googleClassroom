# e_learningapp

Flutter e-learning app with Firebase Auth, Firestore, and Storage.

## Local Run

This project is configured to run against Firebase emulators by default.

1. Start the emulators from `Implementation/e_learningapp/`.
2. Run the app on your target device.

### Start Firebase emulators

Firestore and Storage emulators need Java 21+.

```bash
export JAVA_HOME=/usr/lib/jvm/java-26-openjdk
export PATH="$JAVA_HOME/bin:$PATH"
cd Implementation/e_learningapp
npx -y firebase-tools@15.12.0 emulators:start \
  --project demo-e-learningapp \
  --only auth,firestore,storage
```

### Run the app

```bash
cd Implementation/e_learningapp
flutter run
```

Default emulator host selection:

- Android emulator: `10.0.2.2`
- Linux/macOS/Windows/web: `127.0.0.1`

Override the host only if needed:

```bash
flutter run --dart-define=FIREBASE_EMULATOR_HOST=127.0.0.1
```

## Important Notes

- Emulator mode is enabled by default with `USE_FIREBASE_EMULATORS=true`.
- Data written while running locally goes to the local emulator suite, not to a real Firebase project.
- If you disable emulator mode, you must provide real Firebase config in `lib/src/firebase_options.dart` and `android/app/google-services.json`.


---
## Usefull commands
killing avd emulator process:
```shell
pkill -f 'emulator.*-avd my_avd_36|qemu-system-x86_64.*-avd my_avd_36'
```

starting emulator
```shell
flutter emulators --cold --launch my_avd_36
```

running using x11 onstead of wayland
```shell
QT_QPA_PLATFORM=xcb /opt/android-sdk/emulator/emulator -avd my_avd_36 -gpu host

```
staring local emulated storage
```shell
 export JAVA_HOME=/usr/lib/jvm/java-26-openjdk
 export PATH="$JAVA_HOME/bin:$PATH"
 npx -y firebase-tools@15.12.0 emulators:start --project demo-e-learningapp --only auth,firestore,storage
 ```