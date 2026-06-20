import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'home.dart';
import 'login_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  final authService = AuthService();

  @override
  void initState() {
    super.initState();
    _checkLogin();
  }

  Future<void> _checkLogin() async {
    final logged = await authService.isLogged();

    if (!mounted) return;

    if (logged) {
      final userId = await authService.getUserId();

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => Home(
            userId: userId!,
          ),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginPage(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
