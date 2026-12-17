/// main.dart
/// ──────────
/// App entry point.
///
/// On launch, checks if a JWT token exists in SharedPreferences:
///  • Token found  → go directly to HomeScreen (user stays logged in)
///  • No token     → show LoginScreen
///
/// This means users only need to log in once — the app remembers them.

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'widgets/app_theme.dart';

void main() {
  runApp(const PowerAlertApp());
}

class PowerAlertApp extends StatelessWidget {
  const PowerAlertApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PowerAlert',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const _AuthGate(),
    );
  }
}

/// Decides which screen to show first based on stored token.
class _AuthGate extends StatefulWidget {
  const _AuthGate();

  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> {
  bool _checking = true;
  bool _loggedIn  = false;

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    setState(() {
      _loggedIn = token != null && token.isNotEmpty;
      _checking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Show a branded splash while checking
    if (_checking) {
      return Scaffold(
        backgroundColor: AppColors.primary,
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.bolt, size: 72, color: AppColors.secondary),
              SizedBox(height: 16),
              Text(
                'PowerAlert',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                ),
              ),
              SizedBox(height: 32),
              CircularProgressIndicator(color: Colors.white54, strokeWidth: 2),
            ],
          ),
        ),
      );
    }

    return _loggedIn ? const HomeScreen() : const LoginScreen();
  }
}
