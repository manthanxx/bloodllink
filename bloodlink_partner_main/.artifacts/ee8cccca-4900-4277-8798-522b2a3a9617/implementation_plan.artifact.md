# Blood Link Partner App Frontend Upgrade & Completion Plan

Upgrade the existing Blood Link Partner App into a complete, polished, production-quality frontend matching the Blood Link design system (theme, colors, typography, spacing, cards, buttons, status chips, bottom navigation).

## User Review Required

> [!IMPORTANT]
> This upgrade focuses exclusively on **FRONTEND UI/UX perfection, layout consistency, and completing the partner logistics workflow** (Splash -> Welcome -> Login/Signup -> Verification -> Home -> Delivery Requests -> Delivery Details -> Pickup -> Blood Collection -> Active Delivery / Map -> Hospital Handover -> Delivery Completion -> History -> Profile / Settings / Support). Mock data will remain and be robustly tied together.

## Open Questions

- None. Proceeding with full alignment to the Blood Link theme and end-to-end partner workflow.

## Proposed Changes

### Core Theme & Design System
- Enhance `AppColors`, `AppTheme`, `AppTextStyles`, `AppSpacing`, `AppRadius` for a cohesive Blood Link visual language (deep crimson primary, medical crisp whites, clean status badges, subtle shadows).

### Screens & Widgets Polish
- **HomeDashboardScreen**: Improve online/offline toggle, active delivery card, available requests summary, today's statistics, quick actions, and consistent top app bar.
- **DeliveryRequestsScreen**: Clean filter tabs (All, Urgent, Nearby), polished `DeliveryCard` with precise distance, ETA, blood group chip, component, and quantity.
- **DeliveryDetailsScreen**: Structured sections for Request Info, Pickup Blood Bank, Hospital Receiving Destination, Distance/ETA, and dynamic action buttons based on status.
- **ArrivedAtPickupScreen & BloodCollectionScreen**: Clear handover handover confirmation, blood bag verification, and sign-off steps.
- **DeliveryScreen & MapScreen**: Turn-by-turn routing UI, bottom sheet info panel with Blood Bank & Hospital details, status indicator, and handover triggers.
- **DeliveryCompletionScreen**: Success checkmark, delivery recap, summary of blood units delivered from blood bank to hospital, and return to home action.
- **DeliveryHistoryScreen**: List of completed/cancelled deliveries with search/filter, stats header, and empty states.
- **Profile, Verification, Settings, Support**: Consistent UI layout matching the user app ecosystem.
- **BottomNavBar**: Polished active indicators and 5-item layout (Home, Requests, Notifications, History, Profile).

## Verification Plan

### Automated Tests
- Run `flutter analyze` to ensure zero compilation or linter errors.

### Manual Verification
- Deploy/run on emulator/device to verify smooth navigation across the entire partner delivery lifecycle.
