import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/app_colors.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.isDark,
    this.firstName,
    this.email,
    this.onThemeChanged,
    this.onSignOut,
  });

  final bool isDark;
  final String? firstName;
  final String? email;
  final ValueChanged<bool>? onThemeChanged;
  final Future<void> Function()? onSignOut;

  static const Color _ink = Color(0xFF211A35);

  Color get _surface => isDark ? AppColors.darkSurface : Colors.white;
  Color get _text => isDark ? AppColors.darkTextColor : AppColors.darkText;
  Color get _muted =>
      isDark ? const Color(0xFFAAA1C5) : const Color(0xFF777091);
  Color get _border => isDark ? const Color(0xFF080611) : _ink;

  @override
  Widget build(BuildContext context) {
    final name = firstName?.trim() ?? '';
    final shownName = name.isEmpty ? 'Music fan' : name;
    final initial = shownName[0].toUpperCase();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SvgPicture.asset(
                'assets/images/music_co_logo.svg',
                width: 42,
                height: 42,
              ),
              Expanded(
                child: Text(
                  'Profile',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: _text,
                  ),
                ),
              ),
              IconButton.filled(
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.orange,
                  foregroundColor: _ink,
                ),
                onPressed: () => onThemeChanged?.call(!isDark),
                icon: Icon(
                  isDark ? Icons.wb_sunny_rounded : Icons.nightlight_round,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Container(
                width: 100,
                height: 100,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [AppColors.pink, AppColors.orange],
                  ),
                  border: Border.all(color: _border, width: 3),
                ),
                child: Text(
                  initial,
                  style: const TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.bold,
                    color: _ink,
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Text(
                  shownName,
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: _text,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          _card(
            shadow: AppColors.primary,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _field('NAME', shownName),
                const SizedBox(height: 16),
                _field('EMAIL', email ?? 'Not available'),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _card(
            shadow: AppColors.yellow,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'About Music Co',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _text,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Music Co lets two people listen to the same song at the '
                  'same time, wherever they are. Create a private room, share '
                  'the code, chat, and see how well your music tastes match. '
                  'This version is a demo.',
                  style: TextStyle(height: 1.6, color: _muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.orange,
              foregroundColor: _ink,
              minimumSize: const Size.fromHeight(54),
              side: BorderSide(color: _border, width: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            onPressed: onSignOut == null ? null : () => onSignOut!(),
            icon: const Icon(Icons.logout),
            label: const Text(
              'Log out',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({required Color shadow, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _surface,
        border: Border.all(color: _border, width: 2),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: shadow, offset: const Offset(0, 5))],
      ),
      child: child,
    );
  }

  Widget _field(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: TextStyle(fontWeight: FontWeight.bold, color: _muted),
        ),
        const SizedBox(height: 8),
        _card(
          shadow: AppColors.yellow,
          child: Text(value, style: TextStyle(fontSize: 16, color: _text)),
        ),
      ],
    );
  }
}