import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF1E1D22)
          : const Color(0xFFECE8FA),
      body: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/images/music_co_logo.svg',
              width: 190,
              height: 275,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 5),
            Text(
              'Music Co',
              style: TextStyle(
                fontSize: 44,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : const Color(0xFF1A1430),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Listen together',
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.white70 : const Color(0xFF6B6585),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
