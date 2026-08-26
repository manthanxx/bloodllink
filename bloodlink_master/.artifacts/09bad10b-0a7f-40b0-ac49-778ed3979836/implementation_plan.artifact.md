# Implementation Plan - Blood Link Project Completion

This plan aims to make the Blood Link application fully functional end-to-end, fixing regressions in configuration and ensuring all user flows (Auth, Profile, Request, Tracking, Map) work correctly on real devices.

## User Review Required

> [!IMPORTANT]
> The `GeoapifyConfig` had regressed to a version with hardcoded sample coordinates. I will restore the correct base URLs to ensure dynamic routing and geocoding.

> [!WARNING]
> I will verify and update the Android Manifest to include all necessary location permissions for modern Android versions (foreground location).

## Proposed Changes

### Configuration & Services

#### [MODIFY] [geoapify_config.dart](file:///C:/Users/omppa/StudioProjects/bloodlink/lib/config/maps/geoapify_config.dart)
- Restore correct API base URLs (removing hardcoded lat/long from static strings).

#### [MODIFY] [geoapify_service.dart](file:///C:/Users/omppa/StudioProjects/bloodlink/lib/services/geoapify_service.dart)
- Ensure all methods (`searchAddress`, `getRoute`, etc.) correctly append the API key and dynamic parameters.

#### [MODIFY] [location_service.dart](file:///C:/Users/omppa/StudioProjects/bloodlink/lib/services/location_service.dart)
- Ensure `getLocationStream` and `getCurrentLocation` are robust and handle "Location services disabled" gracefully with clear error messages.

### Authentication & Profile

#### [MODIFY] [auth_repository.dart](file:///C:/Users/omppa/StudioProjects/bloodlink/lib/repositories/auth_repository.dart)
- Ensure Google Sign-In flow also checks for/creates the Firestore user document.

#### [MODIFY] [complete_profile_screen.dart](file:///C:/Users/omppa/StudioProjects/bloodlink/lib/features/profile/complete_profile_screen.dart)
- Ensure all fields (city, state, blood group, etc.) are correctly saved to the Firestore user document.

### Features & UI

#### [MODIFY] [blood_finder_screen.dart](file:///C:/Users/omppa/StudioProjects/bloodlink/lib/features/blood_finder/blood_finder_screen.dart)
- Fix hospital/blood-bank detail display: show real distance and stock (for blood banks).
- Ensure "My Location" button centers correctly using the live GPS stream.

#### [MODIFY] [request_blood_screen.dart](file:///C:/Users/omppa/StudioProjects/bloodlink/lib/features/blood_request/request_blood_screen.dart)
- Ensure the hospital's GeoPoint is correctly captured and saved in the request document.
- Use consistent status strings (e.g., `PENDING`).

#### [MODIFY] [my_requests_screen.dart](file:///C:/Users/omppa/StudioProjects/bloodlink/lib/features/requests/my_requests_screen.dart)
- Add a "Track" button or clear interaction to open the tracking screen.

#### [MODIFY] [request_tracking_screen.dart](file:///C:/Users/omppa/StudioProjects/bloodlink/lib/features/requests/request_tracking_screen.dart)
- Ensure the timeline correctly reflects the current status of the request from Firestore.

### Infrastructure

#### [MODIFY] [AndroidManifest.xml](file:///C:/Users/omppa/StudioProjects/bloodlink/android/app/src/main/AndroidManifest.xml)
- Verify `ACCESS_FINE_LOCATION` and `ACCESS_COARSE_LOCATION` are present.

#### [MODIFY] [seed_firestore.dart](file:///C:/Users/omppa/StudioProjects/bloodlink/lib/tool/seed_firestore.dart)
- Ensure all seeded data has `isMock: true` and realistic coordinates for testing.

## Verification Plan

### Automated Tests
- Run `flutter analyze` to fix any linting or type errors.

### Manual Verification
1. **Auth Flow**: Perform Email Signup -> Profile Completion -> Home.
2. **GPS**: Open Map, verify blue dot appears at current location and centers.
3. **Search**: Search for "Ahmedabad", verify map moves and search marker appears.
4. **Request**: Create a blood request selecting a seeded hospital.
5. **Tracking**: Open "My Requests", click the request, verify tracking timeline shows "PENDING".
6. **Notifications**: Verify mock notifications appear and can be marked as read.
7. **Release**: Build APK and verify it installs on a test device.
