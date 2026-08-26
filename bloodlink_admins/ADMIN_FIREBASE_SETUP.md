# BloodLink Admin & Blood Bank - Firebase Setup Guide

This document describes the canonical Firebase schema, security rules, and infrastructure requirements for the BloodLink ecosystem.

## 1. Firestore Schema (Canonical)

### `users/{uid}`
- `role`: `admin` | `blood_bank` | `partner` | `user`
- `email`: string
- `isActive`: boolean
- `updatedAt`: serverTimestamp

### `blood_banks/{bankId}`
- `ownerUid`: string (ref: `users.uid`)
- `verificationStatus`: `pending` | `verified` | `rejected` | `suspended`
- `inventory`: Subcollection (optional, currently normalized in root collection)

### `blood_inventory/{inventoryId}`
- `bloodBankId`: string (ref: `blood_banks.docId`)
- `bloodGroup`: string (e.g., `oPositive`)
- `component`: string (e.g., `wholeBlood`)
- `availableUnits`: number (>= 0)
- `reservedUnits`: number (>= 0)
- `dispatchedUnits`: number (>= 0)
- `expiryDate`: timestamp

### `blood_requests/{requestId}`
- `status`: `pending` | `searching` | `matched` | `reserved` | `readyForPickup` | `outForDelivery` | `delivered` | `completed` | `cancelled` | `rejected`
- `isEmergency`: boolean
- `hospitalId`: string
- `bloodBankId`: string (assigned)

### `delivery_requests/{deliveryId}`
- `bloodRequestId`: string
- `status`: `pending` | `assigned` | `pickedUp` | `outForDelivery` | `delivered` | `cancelled`
- `pickupToken`: string (secure, anti-replay)
- `deliveryToken`: string (secure, anti-replay)
- `pickupTokenUsed`: boolean
- `deliveryTokenUsed`: boolean

## 2. Security Rules
Deploy the provided `firestore.rules` to your Firebase project. These rules enforce:
- Role-based access control.
- Immutable audit logs.
- Validation for non-negative inventory units.
- Prevention of client-side role elevation.

## 3. Firestore Indexes
Deploy the `firestore.indexes.json` file. Key compound indexes include:
- `blood_inventory`: `bloodBankId` + `availableUnits` (Low stock monitoring)
- `blood_requests`: `bloodBankId` + `status` + `isEmergency` (Priority queue)

## 4. QR Verification Flow
1. **Pickup**: Partner scans QR code at Blood Bank. 
   - Backend/Service verifies `pickupToken` and `pickupTokenUsed == false`.
   - Inventory moves from `reservedUnits` to `dispatchedUnits`.
   - `pickupTokenUsed` is set to `true`.
2. **Delivery**: Partner scans QR code at Hospital.
   - Backend/Service verifies `deliveryToken` and `deliveryTokenUsed == false`.
   - `deliveryTokenUsed` is set to `true`.
   - Blood request marked as `completed`.

## 5. Deployment
```bash
# Deploy Rules and Indexes
firebase deploy --only firestore:rules,firestore:indexes
```

## 6. Test Accounts
Admin accounts must be created/elevated via the Firebase Console or Admin SDK. The `SetupService` can be used in development to seed data but requires manual password entry to prevent credential exposure in source code.
