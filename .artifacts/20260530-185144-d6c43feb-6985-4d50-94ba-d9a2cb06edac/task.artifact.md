# Task Management

- [ ] Refactor and Extract Premium Dashboard
    - [ ] Create `lib/src/features/dashboard/presentation/screens/premium_dashboard.dart`
    - [ ] Update `lib/src/features/main_shell/presentation/screens/main_shell.dart` to use it
- [ ] Create Supporting Screens
    - [ ] `lib/src/features/order/presentation/screens/orders_overview_screen.dart`
    - [ ] `lib/src/features/payment/presentation/screens/payments_overview_screen.dart`
    - [ ] `lib/src/features/reservations/presentation/screens/reservations_screen.dart`
    - [ ] `lib/src/features/settings/presentation/screens/profile_screen.dart`
    - [ ] `lib/src/features/notifications/presentation/widgets/notifications_panel.dart`
- [ ] Wire up Dashboard Data Binding
    - [ ] Connect KPIs to providers
    - [ ] Connect Action Cards to navigation
    - [ ] Connect Live Order Feed to `orderProvider`
    - [ ] Implement real `_MiniFloorPlanPreview`
- [ ] Implement Header Interactivity
    - [ ] Pulse Bell functionality (Notifications Panel)
    - [ ] Avatar functionality (Popup Menu: Profile/Logout)
- [ ] Verify functionality
