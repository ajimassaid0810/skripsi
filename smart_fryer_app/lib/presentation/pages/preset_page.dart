import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/preset_provider.dart';
import '../widgets/shared/error_state_widget.dart';
import '../widgets/shared/loading_widget.dart';

class PresetPage extends ConsumerWidget {
  const PresetPage({super.key});

  static const routeName = '/preset';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final presetsAsync = ref.watch(presetListProvider);
    final activePresetAsync = ref.watch(activePresetProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Preset')),
      body: presetsAsync.when(
        data: (presets) {
          final activePreset = activePresetAsync.asData?.value;

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(activePresetProvider);
              ref.invalidate(presetListProvider);
              await ref.read(presetListProvider.future);
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (activePreset != null)
                  Card(
                    color: const Color(0xFFFFF4D6),
                    child: ListTile(
                      title: Text('Preset Aktif: ${activePreset.presetName}'),
                      subtitle: Text(
                        '${activePreset.minTemperature.toStringAsFixed(0)}-${activePreset.maxTemperature.toStringAsFixed(0)} C | ${activePreset.durationSeconds}s',
                      ),
                    ),
                  )
                else if (activePresetAsync.isLoading)
                  const Card(
                    child: ListTile(
                      title: Text('Preset aktif'),
                      subtitle: Text('Memuat preset aktif...'),
                    ),
                  ),
                const SizedBox(height: 12),
                if (presets.isEmpty)
                  const Card(
                    child: ListTile(
                      title: Text('Belum ada preset'),
                      subtitle: Text(
                        'Preset akan muncul setelah tersedia di backend.',
                      ),
                    ),
                  )
                else
                  ...presets.map(
                    (preset) => Card(
                      child: ListTile(
                        title: Text(preset.presetName),
                        subtitle: Text(
                          'Target ${preset.targetTemperature.toStringAsFixed(1)} C | Danger ${preset.dangerTemperature.toStringAsFixed(1)} C',
                        ),
                        trailing: preset.isActive
                            ? const Chip(label: Text('Aktif'))
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
        error: (error, _) => ErrorStateWidget(
          message: error.toString(),
          onRetry: () {
            ref.invalidate(activePresetProvider);
            ref.invalidate(presetListProvider);
          },
        ),
        loading: () => const LoadingWidget(message: 'Memuat preset...'),
      ),
    );
  }
}
