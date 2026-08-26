# Implementation Plan: Fix Android Build & Force Database Seeding

The Android build is failing due to a Gradle service error (`AndroidLocationsBuildService`). We need to resolve this to run the app on your emulator/device, or use a fallback platform (Chrome) to seed your database.

## User Review Required

> [!IMPORTANT]
> **Android Build Fix**: I will attempt to fix the Gradle error by updating the Android build configuration.
> **Database Seeding**: If the Android build still fails, we will use **Chrome** to seed the database, as it doesn't require Gradle.

## Proposed Changes

### 1. Fix Android Gradle Configuration
- **[MODIFY] [android/app/build.gradle.kts](file:///C:/Users/omppa/StudioProjects/bloodlink/android/app/build.gradle.kts)**: Lower the AGP version or adjust settings to avoid the `AndroidLocationsBuildService` conflict.
- **[MODIFY] [android/settings.gradle.kts](file:///C:/Users/omppa/StudioProjects/bloodlink/android/settings.gradle.kts)**: Ensure plugin versions are compatible.

### 2. Fallback: Seed via Chrome
- If the Android build takes too long to fix, we will run:
  `flutter run -d chrome`
- This will execute the `seedFirestore()` logic and create your collections instantly.

## Verification Plan

### Manual Verification
1. **Fix Gradle**: I will apply changes to the Gradle files.
2. **Test Build**: Run `flutter build apk --debug`.
3. **Seed Check**: If build succeeds, run the app. If it fails, run on Chrome.
4. **Console Verification**: Check Firebase Console for collections.
