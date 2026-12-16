# van_test

A new Flutter project.

## Android 6.0 compatibility

This project targets Android API 23 and newer. Build with **Flutter 3.32.8**
(Dart 3.8.x, pinned in `.fvmrc`) and **JDK 21**. Newer Flutter releases can
raise the Android minimum to API 24 and automatically rewrite `minSdk`.

The Android build uses Gradle 8.13, AGP 8.13.2 and Kotlin 2.2.20.
`shared_preferences_android` is pinned to 2.4.13 to retain API 23 support.
Keep `pubspec.lock` when building this application.

Using FVM with JDK 21 configured:

```powershell
fvm flutter pub get
fvm flutter test
fvm flutter build apk --release
```

For a Samsung J2 (32-bit ARM), use `--target-platform android-arm` to build
a smaller device-specific APK. Omit that option for an APK containing all
supported Android architectures.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
