import 'package:flutter/material.dart';

import '../models/fryer_result_model.dart';
import '../services/app_preferences.dart';
import '../services/fryer_service.dart';
import '../widgets/loading_view.dart';
import '../widgets/status_badge.dart';

class ResultsPage extends StatefulWidget {
  const ResultsPage({super.key});

  @override
  State<ResultsPage> createState() => _ResultsPageState();
}

class _ResultsPageState extends State<ResultsPage> {
  List<FryerResultModel> _results = [];
  bool _isLoading = true;
  String? _error;
  String _baseUrl = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      _baseUrl = await AppPreferences.getBaseUrl();
      final deviceCode = await AppPreferences.getDeviceCode();
      final data = await FryerService.getResults(
        baseUrl: _baseUrl,
        deviceCode: deviceCode,
      );
      if (mounted) setState(() { _results = data; _isLoading = false; _error = null; });
    } on FryerServiceException catch (e) {
      if (mounted) setState(() { _isLoading = false; _error = e.message; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        title: const Text('Riwayat Hasil'),
        backgroundColor: const Color(0xFF1A2035),
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh, size: 20), onPressed: _load),
        ],
      ),
      body: _isLoading
          ? const LoadingView(message: 'Memuat data hasil…')
          : _error != null
              ? ErrorView(message: _error!, onRetry: _load)
              : RefreshIndicator(
                  onRefresh: _load,
                  child: _results.isEmpty
                      ? const EmptyView(
                          message: 'Belum ada hasil penggorengan.\nUpload hasil setelah proses selesai.',
                          icon: Icons.photo_camera_outlined,
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: _results.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (_, i) => _buildCard(_results[i]),
                        ),
                ),
    );
  }

  Widget _buildCard(FryerResultModel r) {
    final imgUrl = r.buildImageUrl(_baseUrl);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Foto
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: imgUrl != null
                  ? Image.network(
                      imgUrl,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _imagePlaceholder(),
                    )
                  : _imagePlaceholder(),
            ),
            const SizedBox(width: 12),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          r.presetName ?? 'Tanpa Preset',
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                      ),
                      ResultStatusBadge(status: r.resultStatus),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _infoText(Icons.thermostat_outlined,
                      r.finalTemperature != null ? '${r.finalTemperature!.toStringAsFixed(1)}°C' : '—'),
                  _infoText(Icons.timer_outlined,
                      r.durationSeconds != null ? '${r.durationSeconds}s' : '—'),
                  if (r.resultNote != null && r.resultNote!.isNotEmpty)
                    _infoText(Icons.notes_outlined, r.resultNote!),
                  _infoText(Icons.calendar_today_outlined, r.finishedAt ?? r.createdAt ?? '—'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      width: 80,
      height: 80,
      color: Colors.grey.shade200,
      child: Icon(Icons.image_not_supported_outlined, size: 28, color: Colors.grey.shade400),
    );
  }

  Widget _infoText(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(
        children: [
          Icon(icon, size: 12, color: Colors.grey.shade500),
          const SizedBox(width: 4),
          Expanded(
            child: Text(text, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
          ),
        ],
      ),
    );
  }
}
