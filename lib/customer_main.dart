import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/customer/screens/menu_screen.dart';
import 'dart:html' as html;

void main() {
  // Parse table ID from URL query parameters
  final uri = Uri.parse(html.window.location.href);
  final tableIdStr = uri.queryParameters['table'];
  final tableId = int.tryParse(tableIdStr ?? '') ?? 0;

  runApp(
    ProviderScope(
      child: CustomerApp(tableId: tableId),
    ),
  );
}

class CustomerApp extends StatelessWidget {
  final int tableId;
  const CustomerApp({super.key, required this.tableId});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Boitex Self-Order',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: AppTheme.primaryBlue),
        textTheme: GoogleFonts.poppinsTextTheme(),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
      ),
      home: tableId == 0 
        ? const Scaffold(body: Center(child: Text('Invalid Table QR Code'))) 
        : MenuScreen(tableId: tableId),
    );
  }
}
