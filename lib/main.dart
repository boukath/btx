import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:boitex_pos/src/core/router/router.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';
import 'package:boitex_pos/src/core/network/waiter_background_service.dart'; // 1. Added import for the background service

// 2. Changed main() to be async so we can await the initialization
void main() async {
  // 3. Crucial: Ensure the Flutter engine is ready before calling native code
  WidgetsFlutterBinding.ensureInitialized();

  // 4. Initialize our custom background service for kitchen alerts
  await WaiterBackgroundService.initialize();

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Boitex POS',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      // Note: Leaving this hardcoded to 'fr' based on your original file
      locale: const Locale('fr'),
    );
  }
}