import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/monitoring_snapshot.dart';
import '../../providers/command_provider.dart';

class EmergencyStopButton extends ConsumerWidget {
  const EmergencyStopButton({
    super.key,
    required this.snapshot,
  });

  final MonitoringSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!snapshot.canEmergencyStop) {
      return const SizedBox.shrink();
    }

    final loading = ref.watch(commandProvider).isLoading;

    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFFC62828),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        onPressed: loading
            ? null
            : () => showDialog<void>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Konfirmasi'),
                    content: const Text('Yakin ingin Emergency Stop?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Batal'),
                      ),
                      FilledButton(
                        onPressed: () {
                          Navigator.pop(context);
                          ref.read(commandProvider.notifier).emergencyStop();
                        },
                        child: const Text('Ya'),
                      ),
                    ],
                  ),
                ),
        icon: loading
            ? const SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(color: Colors.white),
              )
            : const Icon(Icons.warning_rounded),
        label: const Text(
          'STOP SEKARANG',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}
