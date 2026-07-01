import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'presentation/pages/dashboard_page.dart';
import 'presentation/pages/connection_diagnostic_page.dart';
import 'presentation/pages/device_detail_page.dart';
import 'presentation/pages/history_detail_page.dart';
import 'presentation/pages/history_page.dart';
import 'presentation/pages/maintenance_mode_page.dart';
import 'presentation/pages/notification_center_page.dart';
import 'presentation/pages/preset_page.dart';
import 'presentation/pages/sensor_calibration_page.dart';
import 'presentation/pages/settings_page.dart';
import 'presentation/pages/temperature_history_page.dart';
import 'presentation/providers/settings_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: SmartFryerApp()));
}

class SmartFryerApp extends ConsumerStatefulWidget {
  const SmartFryerApp({super.key});

  @override
  ConsumerState<SmartFryerApp> createState() => _SmartFryerAppState();
}

class _SmartFryerAppState extends ConsumerState<SmartFryerApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ref.read(appLifecycleProvider.notifier).setForeground(true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final isForeground = switch (state) {
      AppLifecycleState.resumed => true,
      AppLifecycleState.inactive => true,
      AppLifecycleState.hidden => false,
      AppLifecycleState.paused => false,
      AppLifecycleState.detached => false,
    };
    ref.read(appLifecycleProvider.notifier).setForeground(isForeground);
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appSettingsProvider);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Fryer',
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF070B12),
        fontFamily: 'Roboto',
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF38BDF8),
          secondary: Color(0xFF22C55E),
          surface: Color(0xFF111827),
          error: Color(0xFFEF4444),
        ),
        cardTheme: const CardThemeData(
          color: Color(0xFF111827),
          surfaceTintColor: Colors.transparent,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0B1220),
          foregroundColor: Colors.white,
          centerTitle: false,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: const Color(0xF20B1220),
          indicatorColor: const Color(0x2638BDF8),
          labelTextStyle: MaterialStateProperty.all(
            const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
          ),
        ),
      ),
      routes: {
        HistoryPage.routeName: (_) => const HistoryPage(),
        PresetPage.routeName: (_) => const PresetPage(),
        SettingsPage.routeName: (_) => const SettingsPage(),
        DeviceDetailPage.routeName: (_) => const DeviceDetailPage(),
        TemperatureHistoryPage.routeName: (_) => const TemperatureHistoryPage(),
        NotificationCenterPage.routeName: (_) => const NotificationCenterPage(),
        ConnectionDiagnosticPage.routeName: (_) =>
            const ConnectionDiagnosticPage(),
        MaintenanceModePage.routeName: (_) => const MaintenanceModePage(),
        SensorCalibrationPage.routeName: (_) => const SensorCalibrationPage(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == HistoryDetailPage.routeName) {
          final sessionId = settings.arguments as int;
          return MaterialPageRoute(
            builder: (_) => HistoryDetailPage(sessionId: sessionId),
          );
        }

        return null;
      },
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
    HistoryPage(),
    PresetPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        height: 72,
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.sensors_outlined),
            selectedIcon: Icon(Icons.sensors),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune_outlined),
            selectedIcon: Icon(Icons.tune),
            label: 'Preset',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
