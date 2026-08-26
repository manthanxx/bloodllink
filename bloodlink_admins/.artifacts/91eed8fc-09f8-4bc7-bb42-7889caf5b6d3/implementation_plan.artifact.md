# Implementation Plan - BloodLink Admin & Blood Bank Production Upgrade

This plan outlines the steps to upgrade the BloodLink Admin/Blood Bank application into a production-grade central control system, ensuring synchronization with the User and Partner applications using a canonical Firebase schema.

## User Review Required

> [!IMPORTANT]
> The canonical status values for `BloodRequest` and `DeliveryRequest` will be strictly enforced across the ecosystem. Any existing data in Firestore that uses different status strings might need migration.

## Proposed Changes

### 1. Canonical Schema & Models

Group: `lib/models`

#### [MODIFY] [blood_request.dart](file:///C:/Users/omppa/StudioProjects/bloodlink_admins/lib/models/blood_request.dart)
- Update `RequestStatus` enum to include all canonical values: `pending, searching, matched, reserved, readyForPickup, outForDelivery, delivered, completed, cancelled, rejected`.
- Add `updatedAt` field.

#### [MODIFY] [delivery_request.dart](file:///C:/Users/omppa/StudioProjects/bloodlink_admins/lib/models/delivery_request.dart)
- Ensure status values align with the ecosystem.
- Add fields for QR verification tracking if not present.

#### [MODIFY] [partner.dart](file:///C:/Users/omppa/StudioProjects/bloodlink_admins/lib/models/partner.dart)
- Ensure `PartnerVerificationStatus` includes `suspended`.
- Add `updatedAt` and `isActive` fields.

#### [MODIFY] [hospital.dart](file:///C:/Users/omppa/StudioProjects/bloodlink_admins/lib/models/hospital.dart)
- Add `isActive`, `createdAt`, `updatedAt`, `email`, `latitude`, `longitude`.

---

### 2. Backend Logic & Services

Group: `lib/services`

#### [MODIFY] [firestore_service.dart](file:///C:/Users/omppa/StudioProjects/bloodlink_admins/lib/services/firestore_service.dart)
- **Transactions**: Implement `completeDelivery`, `cancelReservation`, and `releaseReservation` using Firestore transactions.
- **QR Handshake**: Implement anti-replay by marking `pickupToken` and `deliveryToken` as used in `delivery_requests`.
- **Hospital CRUD**: Add methods to create, update, and toggle status for hospitals.
- **Audit Logs**: Ensure all sensitive operations (Partner verification, Inventory changes) are logged.
- **Inventory**: Add validation to prevent negative units.

#### [MODIFY] [setup_service.dart](file:///C:/Users/omppa/StudioProjects/bloodlink_admins/lib/services/setup_service.dart)
- Remove hardcoded credentials.
- Convert to a development utility that can be triggered manually if needed, but not part of standard app flow.

---

### 3. Security & Infrastructure

#### [NEW] [firestore.rules](file:///C:/Users/omppa/StudioProjects/bloodlink_admins/firestore.rules)
- Implement production-grade security rules.
- Enforce role-based access control.
- Prevent client-side role elevation.

#### [NEW] [firestore.indexes.json](file:///C:/Users/omppa/StudioProjects/bloodlink_admins/firestore.indexes.json)
- Define required compound indexes for dashboard metrics and filtered queries (e.g., low stock, emergency requests).

---

### 4. UI & Dashboard Enhancements

Group: `lib/screens`

#### [MODIFY] [admin_dashboard.dart](file:///C:/Users/omppa/StudioProjects/bloodlink_admins/lib/screens/admin/admin_dashboard.dart)
- Ensure real-time metrics for Active/Emergency requests, low stock, and pending partner verifications.

#### [MODIFY] [blood_bank_dashboard.dart](file:///C:/Users/omppa/StudioProjects/bloodlink_admins/lib/screens/blood_bank/blood_bank_dashboard.dart)
- Highlight low-stock blood groups and near-expiry units.

---

### 5. Documentation

#### [NEW] [ADMIN_FIREBASE_SETUP.md](file:///C:/Users/omppa/StudioProjects/bloodlink_admins/ADMIN_FIREBASE_SETUP.md)
- Comprehensive guide for Firestore schema, security rules, indexes, and QR verification flow.

## Verification Plan

### Automated Tests
- Run `flutter test` to ensure existing logic holds. (I'll need to create some unit tests for the new transactional logic).

### Manual Verification
- **Inventory Transaction**: Verify that reserving blood correctly creates a delivery request and updates inventory units.
- **QR Handshake**: Test scanning a pickup QR twice; the second scan must fail.
- **Partner Suspension**: Verify that a suspended partner cannot be assigned to a new delivery.
- **Role Security**: Attempt to modify a user role from a "blood_bank" account (should fail via rules).
