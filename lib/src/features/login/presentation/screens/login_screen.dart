import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Added for saving credentials
import 'package:boitex_pos/src/core/auth/auth_provider.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  // Removed _restaurantIdController
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _rememberMe = false; // Added to track checkbox state

  @override
  void initState() {
    super.initState();
    _loadSavedCredentials(); // Load credentials when screen starts
  }

  // Function to load saved credentials
  Future<void> _loadSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _rememberMe = prefs.getBool('rememberMe') ?? false;
      if (_rememberMe) {
        _usernameController.text = prefs.getString('username') ?? '';
        _passwordController.text = prefs.getString('password') ?? '';
      }
    });
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    // Save or clear credentials based on checkbox
    final prefs = await SharedPreferences.getInstance();
    if (_rememberMe) {
      await prefs.setBool('rememberMe', true);
      await prefs.setString('username', _usernameController.text);
      await prefs.setString('password', _passwordController.text);
    } else {
      await prefs.setBool('rememberMe', false);
      await prefs.remove('username');
      await prefs.remove('password');
    }

    try {
      // Removed restaurant ID from the login call
      await ref.read(authProvider.notifier).login(
        _usernameController.text,
        _passwordController.text,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Colors.white,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppTheme.backgroundLight, Colors.white],
          ),
        ),
        child: LayoutBuilder(
            builder: (context, constraints) {
              final isPhone = constraints.maxWidth < 600;

              return Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(isPhone ? 16.0 : 24.0),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: isPhone ? double.infinity : 450),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(32),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          padding: EdgeInsets.all(isPhone ? 24.0 : 40.0),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(32),
                            border: Border.all(color: Colors.black12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Boitex',
                                      style: (isPhone ? theme.textTheme.headlineMedium : theme.textTheme.displaySmall)?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.primaryBlue,
                                        letterSpacing: -1,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Container(
                                      width: isPhone ? 6 : 8,
                                      height: isPhone ? 6 : 8,
                                      decoration: const BoxDecoration(
                                        color: AppTheme.secondaryRed,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  l10n.loginTitle.toUpperCase(),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    letterSpacing: 2,
                                    color: AppTheme.textSecondary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: isPhone ? 10 : 12,
                                  ),
                                ),
                                SizedBox(height: isPhone ? 32 : 48),

                                TextFormField(
                                  controller: _usernameController,
                                  textInputAction: TextInputAction.next, // Moves to next field
                                  decoration: InputDecoration(
                                    labelText: l10n.usernameLabel,
                                    prefixIcon: const Icon(Icons.person_rounded),
                                  ),
                                  validator: (value) => (value == null || value.isEmpty) ? l10n.fieldRequired : null,
                                ),
                                const SizedBox(height: 20),

                                TextFormField(
                                  controller: _passwordController,
                                  obscureText: _obscurePassword,
                                  textInputAction: TextInputAction.done, // Changes keyboard enter button to "Done"
                                  onFieldSubmitted: (_) => _handleSignIn(), // Triggers login on enter
                                  decoration: InputDecoration(
                                    labelText: l10n.passwordLabel,
                                    prefixIcon: const Icon(Icons.lock_rounded),
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscurePassword ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                                        color: AppTheme.textSecondary,
                                      ),
                                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                                    ),
                                  ),
                                  validator: (value) => (value == null || value.isEmpty) ? l10n.fieldRequired : null,
                                ),
                                const SizedBox(height: 8),

                                // Remember Me Checkbox wrapped in Material to prevent warning
                                Material(
                                  color: Colors.transparent,
                                  child: CheckboxListTile(
                                    title: Text(
                                      "Remember me",
                                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                                    ),
                                    value: _rememberMe,
                                    onChanged: (value) {
                                      setState(() {
                                        _rememberMe = value ?? false;
                                      });
                                    },
                                    controlAffinity: ListTileControlAffinity.leading,
                                    contentPadding: EdgeInsets.zero,
                                    activeColor: AppTheme.primaryBlue,
                                  ),
                                ),

                                SizedBox(height: isPhone ? 24 : 32),

                                SizedBox(
                                  width: double.infinity,
                                  height: 56,
                                  child: ElevatedButton(
                                    onPressed: _isLoading ? null : _handleSignIn,
                                    child: _isLoading
                                        ? const SizedBox(
                                      height: 24,
                                      width: 24,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryBlue),
                                    )
                                        : Text(l10n.signIn.toUpperCase()),
                                  ),
                                ),
                                const SizedBox(height: 16),

                                TextButton(
                                  onPressed: () {},
                                  child: Text(
                                    l10n.forgotPin,
                                    style: const TextStyle(color: AppTheme.secondaryRed),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }
        ),
      ),
    );
  }
}