import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/settings_provider.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  static const routeName = '/settings';

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  late final TextEditingController _espController;
  late final TextEditingController _backendController;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(appSettingsProvider);
    _espController = TextEditingController(text: settings.espIp);
    _backendController = TextEditingController(text: settings.backendBaseUrl);
  }

  @override
  void dispose() {
    _espController.dispose();
    _backendController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final healthAsync = ref.watch(backendHealthProvider);

    if (_espController.text != settings.espIp) {
      _espController.text = settings.espIp;
    }
    if (_backendController.text != settings.backendBaseUrl) {
      _backendController.text = settings.backendBaseUrl;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _espController,
            decoration: const InputDecoration(
              labelText: 'ESP32 IP / URL',
              helperText:
                  'Gunakan 192.168.4.1 saat HP tersambung ke WiFi SmartFryer-ESP32.',
              hintText: '192.168.4.1',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _backendController,
            decoration: const InputDecoration(
              labelText: 'Backend Base URL',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              await ref
                  .read(appSettingsProvider.notifier)
                  .save(
                    espIp: _espController.text,
                    backendBaseUrl: _backendController.text,
                  );
              if (!mounted) return;
              messenger.showSnackBar(
                const SnackBar(content: Text('Pengaturan disimpan.')),
              );
            },
            child: const Text('Simpan'),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              title: const Text('WS URL'),
              subtitle: Text(settings.wsUrl),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Device Code'),
              subtitle: Text(settings.deviceCode),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Laravel Reachable'),
              subtitle: Text(
                healthAsync.when(
                  data: (isOk) => isOk ? 'Reachable' : 'Tidak reachable',
                  error: (_, __) => 'Tidak reachable',
                  loading: () => 'Memeriksa...',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
