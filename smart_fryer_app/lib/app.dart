import 'package:flutter/material.dart';

import 'pages/dashboard_page.dart';
import 'pages/preset_page.dart';
import 'pages/results_page.dart';
import 'pages/settings_page.dart';

/// Root widget aplikasi Smart Fryer dengan BottomNavigationBar.
class SmartFryerApp extends StatelessWidget {
  const SmartFryerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Fryer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A2035),
          brightness: Brightness.light,
        ),
        fontFamily: 'Roboto',
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF4F6F9),
        cardTheme: const CardThemeData(
          color: Colors.white,
          surfaceTintColor: Colors.transparent,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 0,
        ),
      ),
      home: const _MainShell(),
    );
  }
}

class _MainShell extends StatefulWidget {
  const _MainShell();

  @override
  State<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<_MainShell> {
  int _currentIndex = 0;

  static const _pages = <Widget>[
    DashboardPage(),
    PresetPage(),
    ResultsPage(),
    SettingsPage(),
  ];

  static const _items = <BottomNavigationBarItem>[
    BottomNavigationBarItem(
      icon: Icon(Icons.monitor_heart_outlined, size: 22),
      activeIcon: Icon(Icons.monitor_heart, size: 22),
      label: 'Monitoring',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.tune_outlined, size: 22),
      activeIcon: Icon(Icons.tune, size: 22),
      label: 'Preset',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.photo_library_outlined, size: 22),
      activeIcon: Icon(Icons.photo_library, size: 22),
      label: 'Hasil',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.settings_outlined, size: 22),
      activeIcon: Icon(Icons.settings, size: 22),
      label: 'Pengaturan',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF1A2035),
        unselectedItemColor: Colors.grey.shade500,
        backgroundColor: Colors.white,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
        elevation: 8,
        items: _items,
      ),
    );
  }
}
