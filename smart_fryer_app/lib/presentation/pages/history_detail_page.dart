import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/network/backend_url_resolver.dart';
import '../../domain/entities/process_event.dart';
import '../../domain/entities/process_run.dart';
import '../providers/history_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/shared/error_state_widget.dart';
import '../widgets/shared/loading_widget.dart';

class HistoryDetailPage extends ConsumerWidget {
  const HistoryDetailPage({super.key, required this.sessionId});

  static const routeName = '/history/detail';
  final int sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(historyDetailProvider(sessionId));
    final settings = ref.watch(appSettingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Detail History')),
      body: detailAsync.when(
        data: (run) {
          final imageUrl = resolveBackendAssetUrl(
            run.imageUrl,
            settings.apiBaseUrl,
          );

          return RefreshIndicator(
            onRefresh: () async =>
                ref.refresh(historyDetailProvider(sessionId).future),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                _RunSummaryCard(run: run),
                if (imageUrl.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  _ResultPhotoCard(imageUrl: imageUrl),
                ],
                const SizedBox(height: 14),
                _ResultInfoCard(run: run),
                const SizedBox(height: 20),
                Text(
                  'Timeline Proses',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                if (run.events.isEmpty)
                  const Card(
                    child: ListTile(
                      title: Text('Belum ada event'),
                      subtitle: Text('Timeline proses belum tersedia.'),
                    ),
                  )
                else
                  ...run.events.map(
                    (event) => _TimelineEventCard(event: event),
                  ),
              ],
            ),
          );
        },
        error: (error, _) => ErrorStateWidget(
          message: error.toString(),
          onRetry: () => ref.invalidate(historyDetailProvider(sessionId)),
        ),
        loading: () => const LoadingWidget(message: 'Memuat detail history...'),
      ),
    );
  }
}

class _RunSummaryCard extends StatelessWidget {
  const _RunSummaryCard({required this.run});

  final ProcessRun run;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = _statusColor(run.resultStatus ?? run.finalState);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.white.withValues(alpha: .08)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: .14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(Icons.history_rounded, color: statusColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        run.presetName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        DateFormat('dd MMM yyyy, HH:mm').format(run.startedAt),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white60,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _StatusPill(
                  label: _statusLabel(run.resultStatus ?? run.finalState),
                  color: statusColor,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    label: 'Durasi',
                    value: _formatDuration(run.durationSeconds),
                    icon: Icons.timer_outlined,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MetricTile(
                    label: 'Suhu Akhir',
                    value: run.finalTemperature == null
                        ? '-'
                        : '${run.finalTemperature!.toStringAsFixed(1)} C',
                    icon: Icons.thermostat_rounded,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultPhotoCard extends StatelessWidget {
  const _ResultPhotoCard({required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: const [
                Icon(Icons.image_outlined, size: 18, color: Colors.white70),
                SizedBox(width: 8),
                Text(
                  'Foto Hasil Upload',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
          AspectRatio(
            aspectRatio: 4 / 3,
            child: Image.network(
              imageUrl,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return const Center(child: CircularProgressIndicator());
              },
              errorBuilder: (_, __, ___) => const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Gambar tidak bisa dimuat. Cek URL storage/backend.',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultInfoCard extends StatelessWidget {
  const _ResultInfoCard({required this.run});

  final ProcessRun run;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: Colors.white.withValues(alpha: .08)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ringkasan Hasil',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            _InfoRow(label: 'Device', value: run.deviceCode),
            _InfoRow(label: 'State Akhir', value: run.finalState),
            _InfoRow(
              label: 'Selesai',
              value: run.endedAt == null
                  ? '-'
                  : DateFormat('dd MMM yyyy, HH:mm').format(run.endedAt!),
            ),
            _InfoRow(
              label: 'Status Hasil',
              value: _statusLabel(run.resultStatus ?? '-'),
            ),
            if (run.resultNote != null)
              _InfoRow(label: 'Catatan', value: run.resultNote!),
          ],
        ),
      ),
    );
  }
}

class _TimelineEventCard extends StatelessWidget {
  const _TimelineEventCard({required this.event});

  final ProcessEvent event;

  @override
  Widget build(BuildContext context) {
    final color = _eventColor(event.type);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.white.withValues(alpha: .07)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_eventIcon(event.type), color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            event.title,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          DateFormat('HH:mm:ss').format(event.occurredAt),
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      event.description,
                      style: const TextStyle(
                        color: Colors.white70,
                        height: 1.35,
                      ),
                    ),
                    if (event.state != null) ...[
                      const SizedBox(height: 8),
                      _StatusPill(label: event.state!, color: color),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .06),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.white60),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white54,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: .35)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

IconData _eventIcon(String type) {
  return switch (type.toUpperCase()) {
    'COMMAND' => Icons.touch_app_outlined,
    'RESULT' => Icons.verified_outlined,
    _ => Icons.timeline_rounded,
  };
}

Color _eventColor(String type) {
  return switch (type.toUpperCase()) {
    'COMMAND' => const Color(0xFF38BDF8),
    'RESULT' => const Color(0xFF22C55E),
    _ => const Color(0xFFF59E0B),
  };
}

Color _statusColor(String status) {
  final normalized = status.toLowerCase();
  if (normalized.contains('baik') || normalized.contains('finish')) {
    return const Color(0xFF22C55E);
  }
  if (normalized.contains('kurang')) {
    return const Color(0xFFF59E0B);
  }
  if (normalized.contains('gosong') || normalized.contains('gagal')) {
    return const Color(0xFFEF4444);
  }
  return const Color(0xFF38BDF8);
}

String _statusLabel(String status) {
  if (status.isEmpty) return '-';
  return status.replaceAll('_', ' ').toUpperCase();
}

String _formatDuration(int seconds) {
  final minutes = seconds ~/ 60;
  final remaining = seconds % 60;
  if (minutes == 0) return '${remaining}s';
  if (remaining == 0) return '${minutes}m';
  return '${minutes}m ${remaining}s';
}
