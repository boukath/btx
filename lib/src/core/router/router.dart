import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:boitex_pos/src/core/auth/auth_provider.dart';
import 'package:boitex_pos/src/core/auth/models/user.dart';
import 'package:boitex_pos/src/features/login/presentation/screens/login_screen.dart';
import 'package:boitex_pos/src/features/main_shell/presentation/screens/main_shell.dart';
import 'package:boitex_pos/src/features/order/presentation/screens/order_screen.dart';
import 'package:boitex_pos/src/features/payment/presentation/screens/payment_screen.dart';
import 'package:boitex_pos/src/features/settings/presentation/screens/menu_management_screen.dart';
import 'package:boitex_pos/src/features/menu/presentation/screens/menu_display_screen.dart';
import 'package:boitex_pos/src/features/menu/presentation/screens/menu_item_editor_screen.dart';
import 'package:boitex_pos/src/features/menu/models/menu_item.dart';
import 'package:boitex_pos/src/features/settings/presentation/screens/user_management_screen.dart';
import 'package:boitex_pos/src/features/floor_plan/presentation/screens/floor_plan_editor_screen.dart';
import 'package:boitex_pos/src/features/connection/providers/connection_provider.dart';
import 'package:boitex_pos/src/features/connection/presentation/screens/mode_selection_screen.dart';
import 'package:boitex_pos/src/features/connection/presentation/screens/waiter_connection_screen.dart';
import 'package:boitex_pos/src/features/main_shell/presentation/screens/waiter_shell.dart';
import 'package:boitex_pos/src/features/order/presentation/screens/waiter_order_screen.dart';
import 'package:boitex_pos/src/features/kitchen/presentation/screens/chef_kitchen_screen.dart';
import 'package:boitex_pos/src/features/command_centre/presentation/screens/command_centre_screen.dart';
import 'package:boitex_pos/src/features/command_centre/presentation/screens/table_selection_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authStateListener = ValueNotifier<User?>(null);
  final connectionStateListener = ValueNotifier<PosConnectionState?>(null);

  ref.listen<User?>(
    authProvider,
    (previous, next) {
      authStateListener.value = next;
    },
    fireImmediately: true,
  );

  ref.listen<PosConnectionState>(
    connectionProvider,
    (previous, next) {
      connectionStateListener.value = next;
    },
    fireImmediately: true,
  );

  Page<dynamic> fadeTransition(BuildContext context, GoRouterState state, Widget child) {
    return CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 350),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurveTween(curve: Curves.easeOutCubic).animate(animation),
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.1),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
            child: child,
          ),
        );
      },
    );
  }

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: Listenable.merge([authStateListener, connectionStateListener]),
    redirect: (context, state) {
      final user = ref.read(authProvider);
      final connection = ref.read(connectionProvider);
      final isAuth = user != null;
      final isModeSelected = connection.mode != null;
      final isGoingToLogin = state.matchedLocation == '/login';
      final isGoingToModeSelect = state.matchedLocation == '/mode-select';

      if (!isAuth && !isGoingToLogin) {
        return '/login';
      }
      
      if (isAuth) {
        if (!isModeSelected && !isGoingToModeSelect) {
          return '/mode-select';
        }
        
        if (isModeSelected) {
          if (connection.mode == PosMode.client && !connection.isConnected && state.matchedLocation != '/waiter-connect') {
            return '/waiter-connect';
          }
          
          if (user.role == UserRole.chef) {
            return '/chef-kitchen';
          }

          if (isGoingToLogin || isGoingToModeSelect || (connection.mode == PosMode.client && state.matchedLocation == '/main')) {
            return connection.mode == PosMode.main ? '/main' : '/waiter-main';
          }
        }
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => fadeTransition(context, state, const LoginScreen()),
      ),
      GoRoute(
        path: '/mode-select',
        pageBuilder: (context, state) => fadeTransition(context, state, const ModeSelectionScreen()),
      ),
      GoRoute(
        path: '/waiter-connect',
        pageBuilder: (context, state) => fadeTransition(context, state, const WaiterConnectionScreen()),
      ),
      GoRoute(
        path: '/commande-centre',
        pageBuilder: (context, state) {
          final tableIdStr = state.uri.queryParameters['tableId'];
          final tableId = tableIdStr != null ? int.tryParse(tableIdStr) : null;
          return fadeTransition(context, state, CommandCentreScreen(initialTableId: tableId));
        },
      ),
      GoRoute(
        path: '/table-selection',
        pageBuilder: (context, state) => fadeTransition(context, state, const TableSelectionScreen()),
      ),
      GoRoute(
        path: '/main',
        pageBuilder: (context, state) => fadeTransition(context, state, const MainShell()),
      ),
      GoRoute(
        path: '/waiter-main',
        pageBuilder: (context, state) => fadeTransition(context, state, const WaiterShell()),
      ),
      GoRoute(
        path: '/order/:tableId',
        pageBuilder: (context, state) {
          final tableId = int.parse(state.pathParameters['tableId']!);
          return fadeTransition(context, state, OrderScreen(tableId: tableId));
        },
      ),
      GoRoute(
        path: '/waiter-order/:tableId',
        pageBuilder: (context, state) {
          final tableIdStr = state.pathParameters['tableId'];
          final tableId = (tableIdStr != null && tableIdStr != 'none') ? int.tryParse(tableIdStr) : null;
          return fadeTransition(context, state, WaiterOrderScreen(tableId: tableId));
        },
      ),
      GoRoute(
        path: '/payment/:tableId',
        pageBuilder: (context, state) {
          final tableId = int.parse(state.pathParameters['tableId']!);
          return fadeTransition(context, state, PaymentScreen(tableId: tableId));
        },
      ),
      GoRoute(
        path: '/settings/users',
        pageBuilder: (context, state) => fadeTransition(context, state, const UserManagementScreen()),
      ),
      GoRoute(
        path: '/settings/menu',
        pageBuilder: (context, state) => fadeTransition(context, state, const MenuManagementScreen()),
      ),
      GoRoute(
        path: '/settings/menu/display',
        pageBuilder: (context, state) => fadeTransition(context, state, const MenuDisplayScreen()),
      ),
      GoRoute(
        path: '/settings/menu/edit',
        pageBuilder: (context, state) {
          final item = state.extra as MenuItem?;
          return fadeTransition(context, state, MenuItemEditorScreen(item: item));
        },
      ),
      GoRoute(
        path: '/settings/floor-editor',
        pageBuilder: (context, state) => fadeTransition(context, state, const FloorPlanEditorScreen()),
      ),
      GoRoute(
        path: '/chef-kitchen',
        pageBuilder: (context, state) => fadeTransition(context, state, const ChefKitchenScreen()),
      ),
    ],
  );
});
