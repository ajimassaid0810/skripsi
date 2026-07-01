import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/network/backend_url_resolver.dart';
import '../../domain/entities/process_run.dart';
import '../providers/history_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/shared/error_state_widget.dart';
import '../widgets/shared/loading_widget.dart';
import 'history_detail_page.dart';

class HistoryPage extends ConsumerWidget {
  const HistoryPage({super.key});

  static const routeName = '/history';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(historyProvider);
    final settings = ref.watch(appSettingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: historyAsync.when(
        data: (runs) {
          if (runs.isEmpty) {
            return ErrorStateWidget(
              message: 'Belum ada history proses.',
              onRetry: () => ref.invalidate(historyProvider),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => ref.refresh(historyProvider.future),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: runs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final run = runs[index];
                return _HistoryRunCard(
                  run: run,
                  apiBaseUrl: settings.apiBaseUrl,
                  onTap: () => Navigator.pushNamed(
                    context,
                    HistoryDetailPage.routeName,
                    arguments: run.id,
                  ),
                );
              },
            ),
          );
        },
        error: (error, _) => ErrorStateWidget(
          message: error.toString(),
          onRetry: () => ref.invalidate(historyProvider),
        ),
        loading: () => const LoadingWidget(message: 'Memuat history...'),
      ),
    );
  }
}

class _HistoryRunCard extends StatelessWidget {
  const _HistoryRunCard({
    required this.run,
    required this.apiBaseUrl,
    required this.onTap,
  });

  final ProcessRun run;
  final String apiBaseUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = _statusColor(run.resultStatus ?? run.finalState);
    final imageUrl = resolveBackendAssetUrl(run.imageUrl, apiBaseUrl);
    final hasImage = imageUrl.isNotEmpty;

    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: Colors.white.withValues(alpha: .08)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HistoryThumbnail(imageUrl: imageUrl.isEmpty ? null : imageUrl),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            run.presetName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              height: 1.15,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _StatusPill(
                          label: _statusLabel(
                            run.resultStatus ?? run.finalState,
                          ),
                          color: statusColor,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _MetaChip(
                          icon: Icons.schedule_rounded,
                          label: DateFormat(
                            'dd MMM, HH:mm',
                          ).format(run.startedAt),
                        ),
                        _MetaChip(
                          icon: Icons.timer_outlined,
                          label: _formatDuration(run.durationSeconds),
                        ),
                        if (run.finalTemperature != null)
                          _MetaChip(
                            icon: Icons.thermostat_rounded,
                            label:
                                '${run.finalTemperature!.toStringAsFixed(1)} C',
                          ),
                        if (hasImage)
                          const _MetaChip(
                            icon: Icons.image_outlined,
                            label: 'Foto',
                          ),
                      ],
                    ),
                    if (run.resultNote != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        run.resultNote!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white70,
                          height: 1.35,
                        ),
                      ),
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

class _HistoryThumbnail extends StatelessWidget {
  const _HistoryThumbnail({required this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 72,
        height: 72,
        color: const Color(0xFF1F2937),
        child: imageUrl == null
            ? const Icon(Icons.restaurant_menu_rounded, color: Colors.white54)
            : Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.broken_image_outlined,
                  color: Colors.white54,
                ),
              ),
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

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .06),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white60),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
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
