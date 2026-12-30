import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:iptv_player_sports/features/dashboard/screens/main_layout_screen.dart';
import 'package:iptv_player_sports/features/settings/screens/settings_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _go();
  }

  Future<void> _go() async {
    await Future.delayed(const Duration(milliseconds: 2200));
    if (!mounted) return;
    await _navegar();
  }

  Future<void> _navegar() async {
    final prefs = await SharedPreferences.getInstance();
    final server = prefs.getString('server') ?? prefs.getString('url') ?? '';
    final username = prefs.getString('username') ?? '';
    final password = prefs.getString('password') ?? '';
    final loginType = prefs.getString('login_type') ?? 'xtream';
    if (!mounted) return;

    final isLoggedIn = loginType == 'm3u'
        ? (prefs.getString('m3u_url') ?? '').isNotEmpty
        : (server.isNotEmpty && username.isNotEmpty && password.isNotEmpty);

    if (isLoggedIn) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => MainLayoutScreen(
              server: server, username: username, password: password),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              const SettingsScreen(server: '', username: '', password: ''),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final logoWidth = size.width < 700 ? size.width * 0.78 : 420.0;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      body: Center(
        child: Image.asset(
          'assets/images/logo_smp_sport.png',
          width: logoWidth,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}