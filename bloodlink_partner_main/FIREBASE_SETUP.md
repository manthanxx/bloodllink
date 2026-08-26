# BloodLink Partner App — Firebase Setup Guide

This document outlines the Firebase configuration and structure required for the production-ready backend.

## Firebase Console Configuration

1.  **Authentication**:
    *   Enable **Email/Password** sign-in provider.
2.  **Cloud Firestore**:
    *   Initialize Firestore in Production Mode.
    *   Deploy the `firestore.rules` included in the project root.
3.  **Storage** (Optional):
    *   Enable Firebase Storage if profile photo uploads are required.

## Firestore Collections Structure

### `partners/{uid}`
Stores both Delivery Partners and Hospital Admin profiles.
*   `fullName`: String
*   `email`: String
*   `phoneNumber`: String
*   `role`: 'deliveryPartner' | 'hospitalPartner' | 'admin'
*   `verificationStatus`: 'pending' | 'verified' | 'rejected'
*   `isOnline`: Boolean
*   `hospitalInfo`: Map (for hospitalPartner)
    *   `hospitalName`: String
    *   `registrationId`: String
    *   `hospitalType`: String
    *   `emergencyContact`: String
*   `updatedAt`: Server Timestamp

### `delivery_requests/{requestId}`
Stores blood delivery lifecycle data.
*   `bloodGroup`: String
*   `component`: String
*   `quantity`: String
*   `priority`: 'normal' | 'urgent' | 'emergency'
*   `status`: 'requested' | 'accepted' | 'arrivingAtPickup' | 'atPickup' | 'collected' | 'outForDelivery' | 'arrivedAtDestination' | 'delivered' | 'cancelled'
*   `pickupLocation`: Map (LocationModel)
*   `destinationLocation`: Map (LocationModel)
*   `assignedPartnerId`: String (Partner UID)
*   `createdAt`: Server Timestamp
*   `acceptedAt`: Server Timestamp
*   `collectedAt`: Server Timestamp
*   `deliveredAt`: Server Timestamp

### `hospitals/{hospitalId}`
Stores facility information for discovery.
*   `name`: String
*   `type`: String ('Hospital' | 'Blood Bank')
*   `address`: String
*   `city`: String
*   `phone`: String
*   `isVerifiedPartner`: Boolean
*   `services`: Array<String>

### `notifications/{notificationId}`
*   `recipientId`: String (Partner UID)
*   `title`: String
*   `body`: String
*   `type`: 'newRequest' | 'deliveryUpdate' | 'emergency' | 'system'
*   `isRead`: Boolean
*   `createdAt`: Server Timestamp

## Firestore Indexes
The following composite indexes are required:
1.  Collection: `delivery_requests`
    *   `status` (Ascending), `createdAt` (Descending)
2.  Collection: `delivery_requests`
    *   `assignedPartnerId` (Ascending), `status` (Ascending), `createdAt` (Descending)
3.  Collection: `notifications`
    *   `recipientId` (Ascending), `createdAt` (Descending)

## Test Accounts
To test the application, create users manually in the Firebase Auth console and then create their corresponding documents in the `partners` collection with the desired `role`.
