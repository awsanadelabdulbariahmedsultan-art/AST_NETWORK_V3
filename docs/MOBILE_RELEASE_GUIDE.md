# Mobile & Desktop App Release Guide

The `frontend/` directory is pre-configured as a **Progressive Web App (PWA)** (`manifest.json`, `sw.js`, `assets/icon.svg`).

## Option A: Direct PWA Install (Zero Store Fees)
1. Deploy the app over **HTTPS**.
2. Users on Android (Chrome), iOS (Safari → Share → Add to Home Screen), and Desktop (Chrome/Edge) can install it immediately.

## Option B: Package for Google Play (Android) & App Store (iOS) via Capacitor
```bash
npm install @capacitor/core @capacitor/cli @capacitor/android @capacitor/ios
npx cap init "AST Network" "com.astnetwork.app" --web-dir=frontend
npx cap add android
npx cap add ios
npx cap sync
npx cap open android   # Opens Android Studio to build signed AAB/APK
npx cap open ios       # Opens Xcode to build signed IPA
```

## Store Submission Checklist
- Replace `assets/icon.svg` with generated PNG app icons (512x512 for Play Store, 1024x1024 for App Store).
- Configure your production backend API URL over HTTPS instead of relative localhost paths when running inside a native wrapper.
- Prepare a Privacy Policy URL and clear disclaimers regarding crypto assets.
