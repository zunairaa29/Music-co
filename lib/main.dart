import 'package:flutter/material.dart';

import 'core/app_theme.dart';

void main() {
  runApp(const MusicCoApp());
}

class MusicCoApp extends StatefulWidget {
  const MusicCoApp({super.key});

  @override
  State<MusicCoApp> createState() => _MusicCoAppState();
}

class _MusicCoAppState extends State<MusicCoApp> {
  ThemeMode currentTheme = ThemeMode.light;

  void changeTheme() {
    setState(() {
      currentTheme = currentTheme == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Music Co',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: currentTheme,
      home: HomeScreen(
        isDarkMode: currentTheme == ThemeMode.dark,
        onThemeChanged: changeTheme,
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  final bool isDarkMode;
  final VoidCallback onThemeChanged;

  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Music Co'),
        actions: [
          IconButton(
            onPressed: onThemeChanged,
            icon: Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode),
            tooltip: 'Switch Theme',
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.headphones_rounded, size: 70),
            const SizedBox(height: 20),
            const Text(
              'Music Co',
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Listen together. Connect through music.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            Text(
              isDarkMode ? 'Dark Mode' : 'Light Mode',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}
