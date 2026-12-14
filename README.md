# ALADA Wear OS (Flutter in Android Studio)

Separate Flutter Wear OS application workspace for the **ALADA — Emergency & Healthcare Digital Ecosystem**.

## Rules & Contracts
- Project rules: [alada-wear-os-rules.md](.agent/rules/alada-wear-os-rules.md)
- Canonical Backend API & Socket.IO contract: [API_CONTRACT.md](.agent/rules/API_CONTRACT.md)

## Target Configuration
- **Display:** Circular OLED Wear OS (`384x384`, `454x454`)
- **Android SDK:** `minSdk = 30`, `android.hardware.type.watch`, `com.google.android.wearable.standalone = true`
- **Backend URL:**
  - Android Studio Wear OS Emulator: `http://10.0.2.2:4000`
  - Physical Watch on Wi-Fi: configurable LAN IP persisted in `SharedPreferences`
- **Dual-Path Sync:** Bluetooth (`flutter_wear_os_connectivity`) + direct HTTP (Dio) & Socket.IO to `alada-ecosystem/backend`.
