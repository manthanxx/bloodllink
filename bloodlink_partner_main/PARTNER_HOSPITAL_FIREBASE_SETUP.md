# BloodLink Partner + Hospital Firebase Setup

## 1. Firebase Project
Firebase Project ID: `blood-link-4750`

## 2. Collections & Schema

### `users`
- `uid`: String
- `email`: String
- `fullName`: String
- `role`: 'partner' | 'hospital'
- `createdAt`: Timestamp

### `partners`
- `id`: String (UID)
- `role`: 'deliveryPartner' | 'hospitalPartner'
- `fullName`: String
- `email`: String
- `phoneNumber`: String
- `city`: String
- `address`: String
- `vehicleType`: 'bike' | 'scooter' | 'car' | 'van' | 'none'
- `vehicleNumber`: String
- `verificationStatus`: 'pending' | 'verified' | 'rejected' | 'suspended'
- `availabilityStatus`: 'offline' | 'online' | 'busy'
- `totalDeliveries`: Number
- `completedDeliveries`: Number
- `cancelledDeliveries`: Number
- `hospitalInfo`: Map (optional)
- `createdAt`: Timestamp
- `updatedAt`: Timestamp

### `blood_requests` (Created by Hospital)
- `id`: String
- `hospitalId`: String
- `bloodGroup`: String
- `component`: String
- `units`: String
- `priority`: 'Normal' | 'Urgent' | 'Emergency'
- `status`: 'requested' | 'processing' | 'delivering' | 'completed' | 'cancelled'
- `createdAt`: Timestamp
- `patientReference`: String

### `delivery_requests` (Created by Admin/Blood Bank)
- `deliveryRequestId`: String
- `bloodRequestId`: String
- `hospitalId`: String
- `bloodBankId`: String
- `assignedPartnerId`: String (null initially)
- `bloodGroup`: String
- `component`: String
- `units`: String
- `pickupLocation`: Map (name, address, latitude, longitude)
- `destinationLocation`: Map (name, address, latitude, longitude)
- `priority`: 'normal' | 'urgent' | 'emergency'
- `status`: 'requested' | 'accepted' | 'arrivingAtPickup' | 'atPickup' | 'collected' | 'outForDelivery' | 'arrivedAtDestination' | 'delivered' | 'cancelled'
- `createdAt`: Timestamp
- `updatedAt`: Timestamp
- `acceptedAt`: Timestamp
- `pickedUpAt`: Timestamp
- `deliveredAt`: Timestamp

### `verification_tokens` (Secure verification)
- `token`: String (Unique secure reference)
- `purpose`: 'pickup' | 'delivery'
- `deliveryRequestId`: String
- `expiresAt`: Timestamp
- `usedAt`: Timestamp
- `usedBy`: String (UID)

### `delivery_events` (Audit Log)
- `deliveryRequestId`: String
- `bloodRequestId`: String
- `partnerId`: String
- `hospitalId`: String
- `eventType`: String (PARTNER_ACCEPTED, PICKUP_VERIFIED, BLOOD_COLLECTED, DELIVERY_STARTED, DELIVERY_COMPLETED, DELIVERY_CANCELLED)
- `timestamp`: Timestamp
- `actorUid`: String
- `actorRole`: String
- `verificationId`: String (optional)

### `notifications`
- `recipientId`: String
- `title`: String
- `body`: String
- `type`: 'newRequest' | 'deliveryUpdate' | 'system' | 'emergency'
- `requestId`: String
- `isRead`: Boolean
- `createdAt`: Timestamp

## 3. Security Rules (Summary)
- `partners`: Only owner can read/write profile. Admin updates verification status.
- `delivery_requests`: 
    - Partners can read `requested` deliveries.
    - Assigned partner can update status following the state machine.
    - Hospitals can read deliveries where `hospitalId` matches.
- `blood_requests`: Hospitals can read/write own requests.
- `verification_tokens`: Server-side check or strict UID check.
- `delivery_events`: Append-only for authorized roles.

## 4. Delivery State Machine Transitions
1. `requested` → `accepted` (Atomic Transaction)
2. `accepted` → `arrivingAtPickup`
3. `arrivingAtPickup` → `atPickup`
4. `atPickup` → `collected` (Verified by QR)
5. `collected` → `outForDelivery`
6. `outForDelivery` → `arrivedAtDestination`
7. `arrivedAtDestination` → `delivered` (Verified by QR)

## 5. QR Verification Flow
- Blood Bank generates a `pickup` token. Partner scans to move `atPickup` → `collected`.
- Hospital generates a `delivery` token. Partner scans to move `arrivedAtDestination` → `delivered`.
- Tokens are single-use, request-bound, and expire.

## 6. Build & Test
- `flutter pub get`
- `flutter analyze`
- `flutter test`
