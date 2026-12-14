# Project Rules: "ALADA Wear OS" (Flutter in Android Studio)

## 1. Platform & Android Studio Wear OS Standards
- Target strictly **Wear OS circular OLED displays** (`minSdk = 30`, `android.hardware.type.watch`, `com.google.android.wearable.standalone = true`).
- Always wrap root screens in circular-safe padding (`WatchShape` / bezel-safe margins) so zero text or buttons clip on `384x384` or `454x454` round screens.
- Support both **Android Studio Wear OS Emulator** (`http://10.0.2.2:4000` default) and **Physical Watch on Wi-Fi** (configurable LAN IP persisted in `SharedPreferences`).

## 2. Backend Contract & Dual-Path Sync
- ALWAYS read `.agent/rules/API_CONTRACT.md` before writing Dart models, Dio endpoints, or Socket.IO listeners. Match every JSON field and event name 1:1.
- Dual-Path communication: sync with ALADA Mobile over Bluetooth (`flutter_wear_os_connectivity`) when paired, AND maintain direct HTTP/Socket.IO connection to the Backend so the watch works reliably standalone during the hackathon demo.

## 3. Language & Custom Visual Identity
- All UI labels MUST be in **Turkmen (Türkmen dili)** with proper Latin characters (`ä, ö, ü, ý, ň, ž, ş, ç`).
- STRICT NO DEFAULT ICONS: Never use stock `Icons.*` from Material Icons or emojis. Build custom vector `CustomPainter` / `flutter_svg` icons in `lib/widgets/alada_wear_icons.dart`.
- OLED Palette: True Black `#000000` / `#0B1120`, Translucent Glass `rgba(255,255,255,0.08)`, Coral-Red `#E11D48`, Medical Sky Blue `#38BDF8`, Vital Emerald `#059669`, Pure White `#FFFFFF`.
