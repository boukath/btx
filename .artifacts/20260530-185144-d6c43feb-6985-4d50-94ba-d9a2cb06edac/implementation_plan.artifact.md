# Functional Premium Dashboard Implementation

Wire up the redesigned `MainShell` and `_PremiumDashboard` to real application state and navigation, making it a fully functional command centre.

## User Review Required

- **Navigation:** The "New Order" action will switch to the Floor Plan tab (index 1).
- **Placeholder Screens:** Several new screens (OrdersOverview, PaymentsOverview, Reservations, Profile) will be created as `ConsumerWidget`s to replace placeholders.

## Proposed Changes

### Dashboard Component

#### [NEW] [premium_dashboard.dart](file:///I:/project/boitex_pos/lib/src/features/dashboard/presentation/screens/premium_dashboard.dart)

- Extract `_PremiumDashboard` from `main_shell.dart` and convert to `ConsumerWidget`.
- Connect KPI cards to `transactionProvider`, `orderProvider`, and `tableProvider`.
- Connect Action cards to `onTabChange` callback or `GoRouter` routes.
- Connect Live Order feed to `orderProvider` data.
- Implement `_MiniFloorPlanPreview` using `tableProvider`.

### Main Shell

#### [main_shell.dart](file:///I:/project/boitex_pos/lib/src/features/main_shell/presentation/screens/main_shell.dart)

- Import `PremiumDashboard`.
- Replace inline dashboard with `PremiumDashboard` widget.
- Replace placeholder Orders and Payments tabs with `OrdersOverviewScreen` and `PaymentsOverviewScreen`.
- Implement `_PulsingBellIcon` functionality to show `NotificationsPanel`.
- Implement `_buildAvatar` functionality to show a popup menu (Profile/Logout).

### New Feature Screens

#### [NEW] [orders_overview_screen.dart](file:///I:/project/boitex_pos/lib/src/features/order/presentation/screens/orders_overview_screen.dart)
- List of active orders grouped by table.

#### [NEW] [payments_overview_screen.dart](file:///I:/project/boitex_pos/lib/src/features/payment/presentation/screens/payments_overview_screen.dart)
- List of tables ready for payment.

#### [NEW] [reservations_screen.dart](file:///I:/project/boitex_pos/lib/src/features/reservations/presentation/screens/reservations_screen.dart)
- Simple placeholder screen for reservations.

#### [NEW] [profile_screen.dart](file:///I:/project/boitex_pos/lib/src/features/settings/presentation/screens/profile_screen.dart)
- Displays current user profile information.

#### [NEW] [notifications_panel.dart](file:///I:/project/boitex_pos/lib/src/features/notifications/presentation/widgets/notifications_panel.dart)
- Bottom sheet for pending customer orders and other alerts.

---

## Verification Plan

### Manual Verification
- **KPI Cards:** Check if numbers update when orders are added or tables are seated.
- **Action Cards:** Verify "New Order" switches to Floor Plan, "Settings" switches to Settings tab, etc.
- **Live Feed:** Verify active orders appear and tapping navigates to the order screen.
- **Notifications:** Verify the bell count reflects tables with `hasPendingCustomerOrder` and the panel shows them.
- **Avatar Menu:** Verify Logout returns to the login screen.
- **Tabs:** Verify Orders and Payments tabs show the new overview screens.
