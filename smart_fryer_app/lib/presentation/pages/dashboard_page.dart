import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../core/network/ws_connection_status.dart';
import '../../domain/entities/fryer_workflow.dart';
import '../../domain/entities/monitoring_snapshot.dart';
import '../providers/alert_provider.dart';
import '../providers/command_provider.dart';
import '../providers/monitoring_provider.dart';
import '../providers/monitoring_ui_provider.dart';
import '../providers/temperature_history_provider.dart';
import '../widgets/commands/finish_confirm_banner.dart';
import '../widgets/monitoring/fryer_temperature_gauge.dart';
import 'connection_diagnostic_page.dart';
import 'device_detail_page.dart';
import 'maintenance_mode_page.dart';
import 'notification_center_page.dart';
import 'sensor_calibration_page.dart';
import 'temperature_history_page.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  static const routeName = '/';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(operatorAlertCoordinatorProvider);

    ref.listen(commandProvider, (previous, next) {
      next.whenOrNull(
        error: (error, _) {
          HapticFeedback.heavyImpact();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              backgroundColor: const Color(0xFFEF4444),
              content: Text(error.toString()),
            ),
          );
        },
      );
    });

    ref.listen(monitoringUiProvider, (previous, next) {
      final previousPhase = previous?.workflow.phase;
      final currentPhase = next.workflow.phase;
      if (previousPhase == currentPhase) return;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        _showWorkflowNotice(context, next.workflow);
      });
    });

    final uiState = ref.watch(monitoringUiProvider);
    final wsStatus = uiState.wsStatus;
    final snapshot = uiState.snapshot;
    final resolved = snapshot ?? MonitoringSnapshot.empty;
    final history = ref.watch(temperatureHistoryProvider);
    final commandLoading = ref.watch(commandProvider).isLoading;
    final workflow = uiState.workflow;
    final stale = uiState.isStale || wsStatus != WsConnectionStatus.connected;
    final accent = _statusColor(workflow);
    final critical = workflow.isCritical;

    return Scaffold(
      backgroundColor: const Color(0xFF070B12),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0B1220), Color(0xFF101827), Color(0xFF070B12)],
          ),
        ),
        child: SafeArea(
          child: RefreshIndicator(
            color: accent,
            backgroundColor: const Color(0xFF111827),
            onRefresh: () async {
              HapticFeedback.selectionClick();
              ref.invalidate(monitoringSnapshotProvider);
              ref.invalidate(wsStatusProvider);
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 104),
              children: [
                _Header(
                  snapshot: resolved,
                  workflow: workflow,
                  status: wsStatus,
                  stale: stale,
                ),
                const Gap(16),
                if (!uiState.hasSnapshot &&
                    wsStatus == WsConnectionStatus.connecting)
                  const _MonitoringSkeleton()
                else if (!uiState.hasSnapshot &&
                    workflow.phase == FryerWorkflowPhase.offline)
                  _DisconnectedState(message: workflow.hint, status: wsStatus)
                else ...[
                  _HeroMonitoringCard(
                    snapshot: resolved,
                    workflow: workflow,
                    wsStatus: wsStatus,
                    stale: stale,
                    accent: accent,
                    loading: commandLoading,
                  ),
                  const Gap(14),
                  _CookingSessionCard(
                    snapshot: resolved,
                    workflow: workflow,
                    accent: accent,
                  ),
                  const Gap(14),
                  _RealtimeChartCard(history: history, accent: accent),
                  const Gap(14),
                  _DeviceStatusGrid(
                    snapshot: resolved,
                    uiState: uiState,
                    wsStatus: wsStatus,
                    stale: stale,
                    accent: accent,
                  ),
                  if (critical) ...[
                    const Gap(14),
                    _AlertPanel(workflow: workflow, status: wsStatus),
                  ],
                  if (resolved.isWaitingConfirmation) ...[
                    const Gap(14),
                    const FinishConfirmBanner(),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Color _statusColor(FryerWorkflow workflow) {
  return switch (workflow.phase) {
    FryerWorkflowPhase.uninitialized => const Color(0xFF94A3B8),
    FryerWorkflowPhase.initializing => const Color(0xFF38BDF8),
    FryerWorkflowPhase.heating => const Color(0xFF38BDF8),
    FryerWorkflowPhase.ready => const Color(0xFF22C55E),
    FryerWorkflowPhase.cooking => const Color(0xFFF97316),
    FryerWorkflowPhase.finished => const Color(0xFFEAB308),
    FryerWorkflowPhase.systemError => const Color(0xFFEF4444),
    FryerWorkflowPhase.overheat => const Color(0xFFEF4444),
    FryerWorkflowPhase.offline => const Color(0xFFEF4444),
    FryerWorkflowPhase.sensorError => const Color(0xFFEF4444),
  };
}

String _connectionLabel(WsConnectionStatus status, bool stale) {
  return switch (status) {
    WsConnectionStatus.connected => stale ? 'STALE' : 'LIVE',
    WsConnectionStatus.connecting => 'RECONNECT',
    WsConnectionStatus.disconnected => 'OFFLINE',
    WsConnectionStatus.error => 'ERROR',
  };
}

String _formatTime(DateTime? value) {
  if (value == null) return '--:--:--';
  return '${value.hour.toString().padLeft(2, '0')}:'
      '${value.minute.toString().padLeft(2, '0')}:'
      '${value.second.toString().padLeft(2, '0')}';
}

void _showWorkflowNotice(BuildContext context, FryerWorkflow workflow) {
  switch (workflow.phase) {
    case FryerWorkflowPhase.finished:
      HapticFeedback.mediumImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Color(0xFFEAB308),
          content: Text('Batch selesai. Konfirmasi operator dibutuhkan.'),
        ),
      );
      return;
    case FryerWorkflowPhase.overheat:
    case FryerWorkflowPhase.sensorError:
    case FryerWorkflowPhase.systemError:
      HapticFeedback.heavyImpact();
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFF1F0F12),
          surfaceTintColor: Colors.transparent,
          title: Text(
            workflow.headline,
            style: const TextStyle(
              color: Color(0xFFFECACA),
              fontWeight: FontWeight.w900,
            ),
          ),
          content: Text(
            workflow.hint,
            style: const TextStyle(color: Colors.white),
          ),
          actions: [
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text('Mengerti'),
            ),
          ],
        ),
      );
      return;
    case FryerWorkflowPhase.offline:
      HapticFeedback.selectionClick();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF334155),
          content: Text(workflow.hint),
        ),
      );
      return;
    case FryerWorkflowPhase.uninitialized:
    case FryerWorkflowPhase.initializing:
    case FryerWorkflowPhase.heating:
    case FryerWorkflowPhase.ready:
    case FryerWorkflowPhase.cooking:
      return;
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.snapshot,
    required this.workflow,
    required this.status,
    required this.stale,
  });

  final MonitoringSnapshot snapshot;
  final FryerWorkflow workflow;
  final WsConnectionStatus status;
  final bool stale;

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(workflow);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                snapshot.deviceCode.isEmpty
                    ? 'Smart Fryer'
                    : snapshot.deviceCode,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Realtime oil monitoring',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF94A3B8),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        _LivePill(label: _connectionLabel(status, stale), color: color),
        const SizedBox(width: 8),
        IconButton.filledTonal(
          style: IconButton.styleFrom(
            backgroundColor: const Color(0x991F2937),
            foregroundColor: const Color(0xFFCBD5E1),
          ),
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            backgroundColor: const Color(0xFF111827),
            showDragHandle: true,
            builder: (context) => const _QuickActionSheet(),
          ),
          icon: const Icon(Icons.more_horiz_rounded),
        ),
      ],
    );
  }
}

class _HeroMonitoringCard extends StatelessWidget {
  const _HeroMonitoringCard({
    required this.snapshot,
    required this.workflow,
    required this.wsStatus,
    required this.stale,
    required this.accent,
    required this.loading,
  });

  final MonitoringSnapshot snapshot;
  final FryerWorkflow workflow;
  final WsConnectionStatus wsStatus;
  final bool stale;
  final Color accent;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        color: const Color(0xB3121A28),
        border: Border.all(color: accent.withOpacity(0.34)),
        boxShadow: [
          BoxShadow(
            color: accent.withOpacity(0.18),
            blurRadius: 34,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              _StatusBeacon(
                color: accent,
                active: wsStatus == WsConnectionStatus.connected,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  workflow.headline,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              _LivePill(
                label: stale ? 'LAST DATA' : 'REALTIME',
                color: stale ? const Color(0xFFF97316) : accent,
              ),
            ],
          ),
          const Gap(12),
          FryerTemperatureGauge(snapshot: snapshot, workflow: workflow),
          const Gap(10),
          _OperatorActionPanel(
            snapshot: snapshot,
            workflow: workflow,
            loading: loading,
            accent: accent,
          ),
        ],
      ),
    );
  }
}

class _RealtimeChartCard extends StatelessWidget {
  const _RealtimeChartCard({required this.history, required this.accent});

  final List<TemperatureReading> history;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return _GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PanelTitle(
            icon: Icons.show_chart_rounded,
            title: 'Temperature Trend',
            trailing: '${history.length}s',
          ),
          const Gap(8),
          SizedBox(
            height: 86,
            width: double.infinity,
            child: history.length < 2
                ? const _EmptyInlineState(
                    icon: Icons.timeline_rounded,
                    text: 'Waiting for realtime samples',
                  )
                : CustomPaint(
                    painter: _TemperatureChartPainter(
                      readings: history,
                      accent: accent,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _CookingSessionCard extends StatelessWidget {
  const _CookingSessionCard({
    required this.snapshot,
    required this.workflow,
    required this.accent,
  });

  final MonitoringSnapshot snapshot;
  final FryerWorkflow workflow;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final progress = workflow.phase == FryerWorkflowPhase.cooking
        ? (snapshot.timerRemaining > 0 ? 0.64 : 0.0)
        : workflow.heatingProgress;

    return _GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PanelTitle(
            icon: Icons.timer_rounded,
            title: workflow.phase == FryerWorkflowPhase.heating
                ? 'Heating Progress'
                : 'Cooking Session',
            trailing: workflow.phase.name.toUpperCase(),
          ),
          const Gap(14),
          Row(
            children: [
              Expanded(
                child: _MetricTile(
                  label: 'Timer',
                  value: workflow.phase == FryerWorkflowPhase.cooking
                      ? snapshot.timerDisplay
                      : '--:--',
                  color: accent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricTile(
                  label: 'Ready',
                  value: workflow.canStartCooking ? 'YES' : 'WAIT',
                  color: workflow.canStartCooking
                      ? const Color(0xFF22C55E)
                      : const Color(0xFF94A3B8),
                ),
              ),
            ],
          ),
          const Gap(14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              minHeight: 10,
              value: progress,
              backgroundColor: const Color(0xFF1F2937),
              valueColor: AlwaysStoppedAnimation<Color>(accent),
            ),
          ),
        ],
      ),
    );
  }
}

class _DeviceStatusGrid extends StatelessWidget {
  const _DeviceStatusGrid({
    required this.snapshot,
    required this.uiState,
    required this.wsStatus,
    required this.stale,
    required this.accent,
  });

  final MonitoringSnapshot snapshot;
  final MonitoringUiState uiState;
  final WsConnectionStatus wsStatus;
  final bool stale;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final heaterOn = snapshot.heaterStatus.toUpperCase() == 'ON';
    final wifiGood = snapshot.wifiRssi > -75 && snapshot.wifiRssi != 0;

    return _GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _PanelTitle(
            icon: Icons.memory_rounded,
            title: 'Device Health',
            trailing: 'ESP32',
          ),
          const Gap(12),
          _MotorPositionBar(snapshot: snapshot),
          const Gap(12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.95,
            children: [
              _StatusTile(
                icon: Icons.power_settings_new_rounded,
                label: 'Heater',
                value: snapshot.heaterStatus,
                color: heaterOn
                    ? const Color(0xFFF97316)
                    : const Color(0xFF94A3B8),
              ),
              _StatusTile(
                icon: Icons.electrical_services_rounded,
                label: 'Relay',
                value: heaterOn ? 'ACTIVE' : 'IDLE',
                color: heaterOn
                    ? const Color(0xFF22C55E)
                    : const Color(0xFF94A3B8),
              ),
              _StatusTile(
                icon: Icons.wifi_rounded,
                label: 'WiFi',
                value: snapshot.wifiRssi == 0
                    ? 'N/A'
                    : '${snapshot.wifiRssi} dBm',
                color: wifiGood
                    ? const Color(0xFF22C55E)
                    : const Color(0xFFF97316),
              ),
              _StatusTile(
                icon: Icons.sensors_rounded,
                label: 'WebSocket',
                value: _connectionLabel(wsStatus, stale),
                color: accent,
              ),
            ],
          ),
          const Gap(10),
          Text(
            'Last update ${_formatTime(uiState.lastUpdateAt)} | packets ${uiState.packetCount} | duplicates ${uiState.duplicateCount}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: const Color(0xFF94A3B8),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertPanel extends StatelessWidget {
  const _AlertPanel({required this.workflow, required this.status});

  final FryerWorkflow workflow;
  final WsConnectionStatus status;

  @override
  Widget build(BuildContext context) {
    final alerts = workflow.issues.map((issue) => issue.message).toList();

    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0x26EF4444),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0x66EF4444)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded, color: Color(0xFFEF4444)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Critical Alert',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  alerts.isEmpty ? 'Invalid data received' : alerts.join(' | '),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFFFECACA),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OperatorActionPanel extends ConsumerWidget {
  const _OperatorActionPanel({
    required this.snapshot,
    required this.workflow,
    required this.loading,
    required this.accent,
  });

  final MonitoringSnapshot snapshot;
  final FryerWorkflow workflow;
  final bool loading;
  final Color accent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final action = _primaryAction(workflow);

    Future<void> confirm(String label, Future<void> Function() command) async {
      HapticFeedback.selectionClick();
      final approved =
          await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              backgroundColor: const Color(0xFF111827),
              surfaceTintColor: Colors.transparent,
              title: const Text(
                'Konfirmasi',
                style: TextStyle(color: Colors.white),
              ),
              content: Text(
                'Yakin ingin $label?',
                style: const TextStyle(color: Color(0xFFCBD5E1)),
              ),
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

      if (approved) {
        HapticFeedback.mediumImpact();
        await command();
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: action.enabled
                ? action.color
                : const Color(0xFF334155),
            foregroundColor: Colors.white,
            disabledBackgroundColor: const Color(0xFF334155),
            disabledForegroundColor: const Color(0xFF94A3B8),
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          onPressed: loading || !action.enabled
              ? null
              : () => confirm(action.confirmLabel, action.command(ref)),
          icon: loading
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(action.icon),
          label: Text(
            action.label,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
          ),
        ),
        const Gap(10),
        Row(
          children: [
            Expanded(
              child: _SecondaryCommand(
                label: 'Init',
                icon: Icons.restart_alt_rounded,
                enabled: workflow.canInitialize && !loading,
                color: accent,
                onTap: () => confirm(
                  'Inisiasi Sistem',
                  ref.read(commandProvider.notifier).initialize,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SecondaryCommand(
                label: 'Standby',
                icon: Icons.power_rounded,
                enabled: workflow.canStandby && !loading,
                color: accent,
                onTap: () => confirm(
                  'Masuk Standby',
                  ref.read(commandProvider.notifier).enterStandby,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PrimaryAction {
  const _PrimaryAction({
    required this.label,
    required this.confirmLabel,
    required this.icon,
    required this.color,
    required this.enabled,
    required this.command,
  });

  final String label;
  final String confirmLabel;
  final IconData icon;
  final Color color;
  final bool enabled;
  final Future<void> Function() Function(WidgetRef ref) command;
}

_PrimaryAction _primaryAction(FryerWorkflow workflow) {
  if (workflow.phase == FryerWorkflowPhase.overheat ||
      workflow.phase == FryerWorkflowPhase.sensorError) {
    return _PrimaryAction(
      label: 'STOP SEKARANG',
      confirmLabel: 'Emergency Stop',
      icon: Icons.warning_rounded,
      color: const Color(0xFFEF4444),
      enabled: workflow.canEmergencyStop,
      command: (ref) => ref.read(commandProvider.notifier).emergencyStop,
    );
  }

  if (workflow.phase == FryerWorkflowPhase.systemError) {
    return _PrimaryAction(
      label: 'INISIALISASI ULANG',
      confirmLabel: 'Inisialisasi Ulang',
      icon: Icons.restart_alt_rounded,
      color: const Color(0xFFEF4444),
      enabled: workflow.canInitialize,
      command: (ref) => ref.read(commandProvider.notifier).initialize,
    );
  }

  if (workflow.phase == FryerWorkflowPhase.finished) {
    return _PrimaryAction(
      label: 'KONFIRMASI SELESAI',
      confirmLabel: 'Konfirmasi Selesai',
      icon: Icons.task_alt_rounded,
      color: const Color(0xFFEAB308),
      enabled: workflow.canFinishConfirm,
      command: (ref) => ref.read(commandProvider.notifier).finishConfirm,
    );
  }

  if (workflow.phase == FryerWorkflowPhase.cooking) {
    return _PrimaryAction(
      label: 'SEDANG MENGGORENG',
      confirmLabel: '',
      icon: Icons.local_fire_department_rounded,
      color: Color(0xFFF97316),
      enabled: false,
      command: _noopCommand,
    );
  }

  if (workflow.phase == FryerWorkflowPhase.ready ||
      workflow.phase == FryerWorkflowPhase.heating) {
    return _PrimaryAction(
      label: 'MULAI MASAK',
      confirmLabel: 'Mulai Masak',
      icon: Icons.play_arrow_rounded,
      color: const Color(0xFF22C55E),
      enabled: true,
      command: (ref) => ref.read(commandProvider.notifier).start,
    );
  }

  if (workflow.phase == FryerWorkflowPhase.initializing) {
    return _PrimaryAction(
      label: 'CEK SISTEM',
      confirmLabel: '',
      icon: Icons.fact_check_rounded,
      color: const Color(0xFF38BDF8),
      enabled: false,
      command: _noopCommand,
    );
  }

  return _PrimaryAction(
    label: workflow.phase == FryerWorkflowPhase.offline
        ? 'DEVICE OFFLINE'
        : 'INISIALISASI SISTEM',
    confirmLabel: 'Inisialisasi Sistem',
    icon: workflow.phase == FryerWorkflowPhase.offline
        ? Icons.cloud_off_rounded
        : Icons.power_settings_new_rounded,
    color: Color(0xFF64748B),
    enabled: workflow.canInitialize,
    command: (ref) => ref.read(commandProvider.notifier).initialize,
  );
}

Future<void> Function() _noopCommand(WidgetRef ref) => () async {};

class _QuickActionSheet extends StatelessWidget {
  const _QuickActionSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _SheetItem(
              icon: Icons.memory_rounded,
              label: 'Device Detail',
              route: DeviceDetailPage.routeName,
            ),
            _SheetItem(
              icon: Icons.show_chart_rounded,
              label: 'Temperature History',
              route: TemperatureHistoryPage.routeName,
            ),
            _SheetItem(
              icon: Icons.notifications_active_rounded,
              label: 'Notification Center',
              route: NotificationCenterPage.routeName,
            ),
            _SheetItem(
              icon: Icons.cable_rounded,
              label: 'Connection Diagnostic',
              route: ConnectionDiagnosticPage.routeName,
            ),
            _SheetItem(
              icon: Icons.build_rounded,
              label: 'Maintenance Mode',
              route: MaintenanceModePage.routeName,
            ),
            _SheetItem(
              icon: Icons.thermostat_auto_rounded,
              label: 'Sensor Calibration',
              route: SensorCalibrationPage.routeName,
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetItem extends StatelessWidget {
  const _SheetItem({
    required this.icon,
    required this.label,
    required this.route,
  });

  final IconData icon;
  final String label;
  final String route;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF38BDF8)),
      title: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: Color(0xFF64748B),
      ),
      onTap: () {
        Navigator.pop(context);
        Navigator.pushNamed(context, route);
      },
    );
  }
}

class _SecondaryCommand extends StatelessWidget {
  const _SecondaryCommand({
    required this.label,
    required this.icon,
    required this.enabled,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool enabled;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: enabled
            ? color.withOpacity(0.16)
            : const Color(0xFF1F2937),
        foregroundColor: enabled ? color : const Color(0xFF64748B),
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      onPressed: enabled ? onTap : null,
      icon: Icon(icon, size: 18),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xB31F2937),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(0.26)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: const Color(0xFF94A3B8),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _MotorPositionBar extends StatelessWidget {
  const _MotorPositionBar({required this.snapshot});

  final MonitoringSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final label = snapshot.motorPositionLabel;
    final progress = snapshot.motorProgress;
    final color = _motorColor(label);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0x991F2937),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.32)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.speed_rounded, color: color, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Motor Position',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Text(
                '${snapshot.motorDegree} deg',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: const Color(0xFF94A3B8),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const Gap(10),
          LayoutBuilder(
            builder: (context, constraints) {
              const markerWidth = 92.0;
              final markerLeft =
                  (constraints.maxWidth - markerWidth).clamp(
                    0.0,
                    double.infinity,
                  ) *
                  progress;

              return SizedBox(
                height: 52,
                child: Stack(
                  children: [
                    Positioned(
                      left: markerLeft,
                      top: 0,
                      width: markerWidth,
                      child: _MotorStatusPill(label: label, color: color),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 8,
                      child: _MotorProgressTrack(
                        progress: progress,
                        color: color,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 2),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _MotorTickLabel('OFF'),
              _MotorTickLabel('LOW'),
              _MotorTickLabel('MED'),
              _MotorTickLabel('HIGH'),
            ],
          ),
        ],
      ),
    );
  }
}

class _MotorProgressTrack extends StatelessWidget {
  const _MotorProgressTrack({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 16,
        color: const Color(0xFF0F172A),
        child: Stack(
          children: [
            FractionallySizedBox(
              widthFactor: progress,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color.withValues(alpha: 0.62), color],
                  ),
                ),
              ),
            ),
            Row(
              children: List.generate(
                3,
                (index) => Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      width: index == 2 ? 0 : 1,
                      height: 16,
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MotorStatusPill extends StatelessWidget {
  const _MotorStatusPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _MotorTickLabel extends StatelessWidget {
  const _MotorTickLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: const Color(0xFF94A3B8),
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

Color _motorColor(String label) {
  return switch (label) {
    'LOW' => const Color(0xFF38BDF8),
    'MEDIUM' => const Color(0xFFEAB308),
    'HIGH' => const Color(0xFFF97316),
    _ => const Color(0xFF94A3B8),
  };
}

class _StatusTile extends StatelessWidget {
  const _StatusTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0x991F2937),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x2238BDF8)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: color, fontWeight: FontWeight.w900),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PanelTitle extends StatelessWidget {
  const _PanelTitle({
    required this.icon,
    required this.title,
    required this.trailing,
  });

  final IconData icon;
  final String title;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF38BDF8), size: 20),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        Text(
          trailing,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: const Color(0xFF94A3B8),
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _GlassPanel extends StatelessWidget {
  const _GlassPanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0x99121A28),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0x2638BDF8)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 22,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _LivePill extends StatelessWidget {
  const _LivePill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.36)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w900,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _StatusBeacon extends StatelessWidget {
  const _StatusBeacon({required this.color, required this.active});

  final Color color;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: active ? 0.65 : 1, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeInOut,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.58),
              blurRadius: active ? 18 : 4,
            ),
          ],
        ),
      ),
    );
  }
}

class _MonitoringSkeleton extends StatelessWidget {
  const _MonitoringSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        _SkeletonBlock(height: 420),
        Gap(14),
        _SkeletonBlock(height: 170),
        Gap(14),
        _SkeletonBlock(height: 220),
      ],
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.35, end: 0.85),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeInOut,
      builder: (context, value, _) => Container(
        height: height,
        decoration: BoxDecoration(
          color: Color.lerp(
            const Color(0xFF111827),
            const Color(0xFF1F2937),
            value,
          ),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: const Color(0x2238BDF8)),
        ),
      ),
    );
  }
}

class _DisconnectedState extends StatelessWidget {
  const _DisconnectedState({required this.message, required this.status});

  final String message;
  final WsConnectionStatus status;

  @override
  Widget build(BuildContext context) {
    return _GlassPanel(
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            color: Color(0xFFEF4444),
            size: 52,
          ),
          const Gap(12),
          Text(
            'ESP32 not responding',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w900,
            ),
          ),
          const Gap(8),
          Text(
            status == WsConnectionStatus.connecting
                ? 'Trying to reconnect websocket'
                : message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF94A3B8),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyInlineState extends StatelessWidget {
  const _EmptyInlineState({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: const Color(0xFF64748B)),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              color: Color(0xFF94A3B8),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _TemperatureChartPainter extends CustomPainter {
  _TemperatureChartPainter({required this.readings, required this.accent});

  final List<TemperatureReading> readings;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final temps = readings.map((r) => r.temperature).toList();
    final minRaw = temps.reduce((a, b) => a < b ? a : b);
    final maxRaw = temps.reduce((a, b) => a > b ? a : b);
    final minTemp = math.max(0.0, minRaw - 8).toDouble();
    final maxTemp = math.max(220.0, maxRaw + 8).toDouble();
    final range = math.max(1.0, maxTemp - minTemp).toDouble();

    final gridPaint = Paint()
      ..color = const Color(0x1FFFFFFF)
      ..strokeWidth = 1;
    for (var i = 0; i < 4; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    Offset pointFor(int index, double temp) {
      final x = readings.length == 1
          ? size.width
          : size.width * index / (readings.length - 1);
      final y = size.height - ((temp - minTemp) / range * size.height);
      return Offset(x, y.clamp(0.0, size.height).toDouble());
    }

    final points = <Offset>[];
    for (var i = 0; i < readings.length; i++) {
      points.add(pointFor(i, readings[i].temperature));
    }

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final previous = points[i - 1];
      final current = points[i];
      final control = Offset((previous.dx + current.dx) / 2, previous.dy);
      path.quadraticBezierTo(control.dx, control.dy, current.dx, current.dy);
    }

    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [accent.withOpacity(0.18), accent.withOpacity(0.01)],
      ).createShader(Offset.zero & size);
    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..color = accent
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, linePaint);

    final last = pointFor(readings.length - 1, readings.last.temperature);
    canvas.drawCircle(last, 5, Paint()..color = accent);
    canvas.drawCircle(
      last,
      9,
      Paint()
        ..color = accent.withOpacity(0.2)
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant _TemperatureChartPainter oldDelegate) {
    return oldDelegate.readings != readings || oldDelegate.accent != accent;
  }
}
