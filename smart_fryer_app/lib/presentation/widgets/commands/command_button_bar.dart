import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/monitoring_snapshot.dart';
import '../../providers/command_provider.dart';

class CommandButtonBar extends ConsumerWidget {
  const CommandButtonBar({
    super.key,
    required this.snapshot,
  });

  final MonitoringSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loading = ref.watch(commandProvider).isLoading;
    final primary = _primaryAction(snapshot);
    final accent = _accentColor(snapshot);

    Future<void> confirm(String commandName, VoidCallback action) async {
      final approved = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Konfirmasi'),
              content: Text('Yakin ingin $commandName?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Ya'),
                ),
              ],
            ),
          ) ??
          false;

      if (approved) action();
    }

    Widget buildButton({
      required String label,
      required bool enabled,
      required VoidCallback onPressed,
      Color? color,
      Color? foregroundColor,
      double vertical = 14,
    }) {
      return Expanded(
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: color,
            foregroundColor: foregroundColor,
            padding: EdgeInsets.symmetric(vertical: vertical),
            disabledBackgroundColor: const Color(0xFFD4D4D8),
            disabledForegroundColor: const Color(0xFF71717A),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
          ),
          onPressed: loading || !enabled ? null : onPressed,
          child: loading
              ? const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(label),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140F172A),
            blurRadius: 28,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Aksi Operator',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF0F172A),
                ),
          ),
          const SizedBox(height: 6),
          Text(
            primary.hint,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF64748B),
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: primary.color,
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFFD4D4D8),
                disabledForegroundColor: const Color(0xFF71717A),
                padding: const EdgeInsets.symmetric(vertical: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              onPressed: loading || !primary.enabled
                  ? null
                  : () => confirm(primary.confirmLabel, primary.onPressed(ref)),
              icon: loading
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(primary.icon),
              label: Text(
                primary.label,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.4,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              buildButton(
                label: 'Inisiasi',
                enabled: snapshot.canInitialize,
                color: const Color(0xFF0F172A),
                foregroundColor: Colors.white,
                onPressed: () => confirm(
                  'Inisiasi Sistem',
                  () => ref.read(commandProvider.notifier).initialize(),
                ),
              ),
              const SizedBox(width: 10),
              buildButton(
                label: 'Standby',
                enabled: snapshot.canEnterStandby,
                color: accent.withOpacity(0.15),
                foregroundColor: accent,
                onPressed: () => confirm(
                  'Masuk Standby',
                  () => ref.read(commandProvider.notifier).enterStandby(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Color _accentColor(MonitoringSnapshot snapshot) {
  if (snapshot.isDangerZone) return const Color(0xFFC62828);
  if (snapshot.isCooking || snapshot.isHeavyLoadZone) {
    return const Color(0xFFEF6C00);
  }
  if (snapshot.isIdealZone || snapshot.isReady) return const Color(0xFF2E7D32);
  if (snapshot.isHeatingZone || snapshot.isPreheating || snapshot.isInitializing) {
    return const Color(0xFF1565C0);
  }
  return const Color(0xFF6B7280);
}

_PrimaryAction _primaryAction(MonitoringSnapshot snapshot) {
  if (snapshot.isDangerZone || snapshot.isError) {
    return _PrimaryAction(
      label: 'STOP SEKARANG',
      hint: 'Minyak terlalu panas. Hentikan proses untuk keamanan.',
      color: const Color(0xFFC62828),
      icon: Icons.warning_rounded,
      enabled: snapshot.canEmergencyStop,
      confirmLabel: 'Emergency Stop',
      onPressed: (ref) => () => ref.read(commandProvider.notifier).emergencyStop(),
    );
  }

  if (snapshot.isWaitingConfirmation || snapshot.canFinishConfirm) {
    return _PrimaryAction(
      label: 'KONFIRMASI SELESAI',
      hint: 'Batch selesai. Operator perlu konfirmasi.',
      color: const Color(0xFFEAB308),
      icon: Icons.task_alt_rounded,
      enabled: snapshot.canFinishConfirm,
      confirmLabel: 'Konfirmasi Selesai',
      onPressed: (ref) => () => ref.read(commandProvider.notifier).finishConfirm(),
    );
  }

  if (snapshot.isCooking || snapshot.processActive) {
    return _PrimaryAction(
      label: 'SEDANG MENGGORENG',
      hint: 'Proses aktif. Pantau suhu dan timer.',
      color: const Color(0xFFEF6C00),
      icon: Icons.local_fire_department_rounded,
      enabled: false,
      confirmLabel: '',
      onPressed: (_) => () {},
    );
  }

  if (snapshot.canStart || snapshot.isPreheating) {
    return _PrimaryAction(
      label: 'MULAI GORENG',
      hint: snapshot.isPreheating
          ? 'Command dikirim ke firmware, firmware yang menentukan kesiapan.'
          : 'Suhu berada di zona ideal untuk fried chicken.',
      color: const Color(0xFF16A34A),
      icon: Icons.play_arrow_rounded,
      enabled: true,
      confirmLabel: 'Mulai Goreng',
      onPressed: (ref) => () => ref.read(commandProvider.notifier).start(),
    );
  }

  return _PrimaryAction(
    label: 'BELUM READY',
    hint: 'Tunggu minyak mencapai suhu kerja.',
    color: const Color(0xFF9CA3AF),
    icon: Icons.hourglass_top_rounded,
    enabled: false,
    confirmLabel: '',
    onPressed: (_) => () {},
  );
}

class _PrimaryAction {
  const _PrimaryAction({
    required this.label,
    required this.hint,
    required this.color,
    required this.icon,
    required this.enabled,
    required this.confirmLabel,
    required this.onPressed,
  });

  final String label;
  final String hint;
  final Color color;
  final IconData icon;
  final bool enabled;
  final String confirmLabel;
  final VoidCallback Function(WidgetRef ref) onPressed;
}
