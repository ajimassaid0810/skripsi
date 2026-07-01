import 'dart:async';

import 'package:flutter/material.dart';

import '../models/monitoring_model.dart';
import '../models/preset_model.dart';
import '../services/app_preferences.dart';
import '../services/fryer_service.dart';
import '../widgets/loading_view.dart';
import '../widgets/monitoring_card.dart';
import '../widgets/primary_button.dart';
import '../widgets/status_badge.dart';
import '../widgets/temperature_card.dart';
import 'results_page.dart';
import 'upload_result_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  MonitoringModel? _monitoring;
  PresetModel? _preset;
  bool _isLoading = true;
  bool _isCommandLoading = false;
  String? _errorMessage;
  Timer? _timer;

  String _baseUrl = '';
  String _deviceCode = '';

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadConfig() async {
    _baseUrl = await AppPreferences.getBaseUrl();
    _deviceCode = await AppPreferences.getDeviceCode();
    await _fetchData();
    _startPolling();
  }

  void _startPolling() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _fetchData());
  }

  Future<void> _fetchData() async {
    try {
      final monitoring = await FryerService.getLatestMonitoring(
        baseUrl: _baseUrl,
        deviceCode: _deviceCode,
      );
      final preset = await FryerService.getActivePreset(
        baseUrl: _baseUrl,
        deviceCode: _deviceCode,
      );

      if (!mounted) return;

      setState(() {
        _monitoring = monitoring;
        _preset = preset;
        _isLoading = false;
        _errorMessage = null;
      });
    } on FryerServiceException catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = e.message;
      });
    }
  }

  void _onRefresh() {
    setState(() => _isLoading = true);
    _fetchData();
  }

  Future<void> _runBackendCommand(
    String commandType, {
    String? motorPosition,
    String? standbyMode,
    String? successMessage,
  }) async {
    setState(() => _isCommandLoading = true);

    try {
      await FryerService.sendBackendCommand(
        baseUrl: _baseUrl,
        deviceCode: _deviceCode,
        commandType: commandType,
        motorPosition: motorPosition,
        standbyMode: standbyMode,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(successMessage ?? 'Perintah berhasil dikirim ke backend.'),
          backgroundColor: Colors.green,
        ),
      );

      await Future<void>.delayed(const Duration(milliseconds: 1800));
      await _fetchData();
    } on FryerServiceException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: Colors.red.shade600,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isCommandLoading = false);
      }
    }
  }

  void _goToUpload() {
    final monitoring = _monitoring;
    if (monitoring == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => UploadResultPage(monitoring: monitoring),
      ),
    ).then((_) => _fetchData());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Smart Fryer',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              'Industrial Workflow Monitor',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.normal,
                color: Colors.white70,
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF1A2035),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, size: 20),
            onPressed: _onRefresh,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const LoadingView(message: 'Menghubungkan ke backend...')
          : _errorMessage != null && _monitoring == null
              ? ErrorView(message: _errorMessage!, onRetry: _onRefresh)
              : _buildContent(),
    );
  }

  Widget _buildContent() {
    final m = _monitoring;
    final p = _preset;

    final displayStatus = m?.displayStatus ?? 'OFFLINE';
    final currentState = m?.currentState ?? 'IDLE';
    final isError = currentState == 'ERROR' ||
        (m?.sensorStatus ?? '').toUpperCase().contains('ERROR');
    final waitingConfirmation = m?.waitingConfirmation ?? false;
    final finishConfirmed = (m?.processFinished ?? false) && !waitingConfirmation;
    final targetTemp = m?.targetTemperature ?? (p != null ? (p.minTemp + p.maxTemp) / 2 : null);

    return RefreshIndicator(
      onRefresh: _fetchData,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TemperatureCard(
            temperature: m?.currentTemperature ?? m?.temperature,
            status: displayStatus,
            isError: isError,
          ),
          const SizedBox(height: 12),

          if (_errorMessage != null)
            _warningBanner(
              message: _errorMessage!,
              background: Colors.orange.shade50,
              border: Colors.orange.shade200,
              foreground: Colors.orange.shade800,
              icon: Icons.warning_amber_rounded,
            ),

          if (waitingConfirmation)
            _warningBanner(
              message:
                  'State WAITING_CONFIRMATION aktif. Buzzer tetap aktif sampai operator mengirim command FINISH.',
              background: const Color(0xFFFFF4D6),
              border: const Color(0xFFE8BF5A),
              foreground: const Color(0xFF8A5A00),
              icon: Icons.notifications_active_rounded,
            ),

          MonitoringCard(
            title: 'Workflow Runtime',
            rows: [
              InfoRow(
                label: 'Current State',
                valueWidget: StatusBadge(status: currentState, fontSize: 11),
              ),
              InfoRow(label: 'Display Status', value: displayStatus),
              InfoRow(
                label: 'Target Temp',
                value: targetTemp != null ? '${targetTemp.toStringAsFixed(1)} C' : '-',
              ),
              InfoRow(
                label: 'Heater',
                valueWidget: _statePill(
                  label: m?.heaterStatus ?? 'OFF',
                  background: _heaterColor(m?.heaterStatus),
                  foreground: Colors.white,
                ),
              ),
              InfoRow(label: 'Motor Degree', value: '${m?.motorDegree ?? 0} deg'),
              InfoRow(label: 'Motor Posisi', value: m?.motorStatus ?? 'OFF'),
              InfoRow(label: 'Buzzer', value: m?.buzzerStatus ?? 'OFF'),
              InfoRow(label: 'Koneksi', value: m?.onlineStatus ?? 'OFFLINE'),
              InfoRow(label: 'Last Seen', value: m?.lastSeen ?? m?.updatedAt ?? '-'),
            ],
          ),
          const SizedBox(height: 12),

          MonitoringCard(
            title: 'Preset dan Process',
            rows: [
              InfoRow(label: 'Nama Preset', value: p?.presetName ?? m?.presetName ?? '-'),
              InfoRow(
                label: 'Min / Max',
                value: '${m?.minTemperature?.toStringAsFixed(1) ?? p?.minTemp ?? '-'} C / ${m?.maxTemperature?.toStringAsFixed(1) ?? p?.maxTemp ?? '-'} C',
              ),
              InfoRow(
                label: 'Durasi',
                value: '${m?.durationSeconds ?? p?.durationSeconds ?? 0} detik',
              ),
              InfoRow(label: 'Timer Remaining', value: '${m?.timerRemaining ?? 0} detik'),
              InfoRow(label: 'Wait Confirm', value: waitingConfirmation ? 'YA' : 'TIDAK'),
              InfoRow(label: 'Finish Confirmed', value: finishConfirmed ? 'YA' : 'TIDAK'),
              InfoRow(label: 'Standby Finish', value: m?.finishStandbyMode ?? 'OFF'),
              InfoRow(label: 'WiFi RSSI', value: m?.wifiRssi != null ? '${m!.wifiRssi} dBm' : '-'),
            ],
          ),
          const SizedBox(height: 12),

          MonitoringCard(
            title: 'Command Permissions',
            rows: [
              InfoRow(label: 'Can Initialize', value: (m?.canInitialize ?? false) ? 'YA' : 'TIDAK'),
              InfoRow(label: 'Can Start', value: (m?.canStart ?? false) ? 'YA' : 'TIDAK'),
              InfoRow(label: 'Can Finish', value: (m?.canFinishConfirm ?? false) ? 'YA' : 'TIDAK'),
              InfoRow(label: 'Can Standby', value: (m?.canEnterStandby ?? false) ? 'YA' : 'TIDAK'),
              InfoRow(label: 'Manual Override', value: (m?.canManualOverride ?? false) ? 'DIIZINKAN' : 'TERKUNCI'),
              InfoRow(label: 'Emergency Stop', value: (m?.canEmergencyStop ?? false) ? 'YA' : 'TIDAK'),
            ],
          ),
          const SizedBox(height: 12),

          MonitoringCard(
            title: 'Kontrol Via Backend',
            rows: [
              InfoRow(label: 'Backend URL', value: _baseUrl),
              const InfoRow(
                label: 'Mode',
                value: 'App mengirim command ke backend, backend memvalidasi state, lalu ESP32 mengambil command.',
              ),
            ],
          ),
          const SizedBox(height: 10),

          PrimaryButton(
            label: 'Inisiasi Sistem',
            icon: Icons.power_settings_new_rounded,
            isLoading: _isCommandLoading,
            onPressed: (m?.canInitialize ?? false)
                ? () => _runBackendCommand(
                      'INITIALIZE',
                      successMessage: 'Command initialize dikirim ke backend.',
                    )
                : null,
            color: const Color(0xFF1F2937),
          ),
          const SizedBox(height: 10),

          PrimaryButton(
            label: 'Start Cooking',
            icon: Icons.play_arrow_rounded,
            isLoading: _isCommandLoading,
            onPressed: (m?.canStart ?? false)
                ? () => _runBackendCommand(
                      'START',
                      successMessage: 'Command start dikirim ke backend.',
                    )
                : null,
            color: Colors.green.shade600,
          ),
          const SizedBox(height: 10),

          PrimaryButton(
            label: 'Finish Confirm',
            icon: Icons.check_circle_outline_rounded,
            isLoading: _isCommandLoading,
            onPressed: (m?.canFinishConfirm ?? false)
                ? () => _runBackendCommand(
                      'FINISH',
                      successMessage: 'Command finish dikirim ke backend.',
                    )
                : null,
            color: const Color(0xFFF59E0B),
          ),
          const SizedBox(height: 10),

          PrimaryButton(
            label: 'Masuk Standby',
            icon: Icons.pause_circle_outline_rounded,
            isLoading: _isCommandLoading,
            onPressed: (m?.canEnterStandby ?? false)
                ? () => _runBackendCommand(
                      'ENTER_STANDBY',
                      successMessage: 'Command standby dikirim ke backend.',
                    )
                : null,
            color: Colors.blueGrey.shade600,
          ),
          const SizedBox(height: 10),

          PrimaryButton(
            label: 'Emergency Stop',
            icon: Icons.emergency_rounded,
            isLoading: _isCommandLoading,
            onPressed: (m?.canEmergencyStop ?? false)
                ? () => _runBackendCommand(
                      'EMERGENCY_STOP',
                      successMessage: 'Command emergency stop dikirim ke backend.',
                    )
                : null,
            color: Colors.red.shade700,
          ),
          const SizedBox(height: 12),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _commandChip(
                label: 'Standby OFF',
                enabled: true,
                onTap: () => _runBackendCommand(
                  'SET_STANDBY_MODE',
                  standbyMode: 'OFF',
                  successMessage: 'Standby mode OFF dikirim ke backend.',
                ),
              ),
              _commandChip(
                label: 'Standby LOW',
                enabled: true,
                onTap: () => _runBackendCommand(
                  'SET_STANDBY_MODE',
                  standbyMode: 'LOW',
                  successMessage: 'Standby mode LOW dikirim ke backend.',
                ),
              ),
              _commandChip(
                label: 'Sync Preset',
                enabled: m?.canInitialize ?? false,
                onTap: () => _runBackendCommand(
                  'SYNC_PRESET',
                  successMessage: 'Command sync preset dikirim ke backend.',
                ),
              ),
              _commandChip(
                label: 'Kirim Log',
                enabled: true,
                onTap: () => _runBackendCommand(
                  'SEND_LOG',
                  successMessage: 'Command kirim log dikirim ke backend.',
                ),
              ),
              _commandChip(
                label: 'Test Buzzer',
                enabled: m?.canManualOverride ?? false,
                onTap: () => _runBackendCommand(
                  'TEST_BUZZER',
                  successMessage: 'Command test buzzer dikirim ke backend.',
                ),
              ),
              _commandChip(
                label: 'Motor OFF',
                enabled: m?.canManualOverride ?? false,
                onTap: () => _runBackendCommand(
                  'SET_MOTOR',
                  motorPosition: 'OFF',
                  successMessage: 'Command motor OFF dikirim ke backend.',
                ),
              ),
              _commandChip(
                label: 'Motor LOW',
                enabled: m?.canManualOverride ?? false,
                onTap: () => _runBackendCommand(
                  'SET_MOTOR',
                  motorPosition: 'LOW',
                  successMessage: 'Command motor LOW dikirim ke backend.',
                ),
              ),
              _commandChip(
                label: 'Motor MID',
                enabled: m?.canManualOverride ?? false,
                onTap: () => _runBackendCommand(
                  'SET_MOTOR',
                  motorPosition: 'MEDIUM',
                  successMessage: 'Command motor MID dikirim ke backend.',
                ),
              ),
              _commandChip(
                label: 'Motor HIGH',
                enabled: m?.canManualOverride ?? false,
                onTap: () => _runBackendCommand(
                  'SET_MOTOR',
                  motorPosition: 'HIGH',
                  successMessage: 'Command motor HIGH dikirim ke backend.',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (m?.canUploadResult ?? false)
            PrimaryButton(
              label: 'Upload Hasil Penggorengan',
              icon: Icons.upload_rounded,
              onPressed: _goToUpload,
              color: Colors.teal,
            ),

          const SizedBox(height: 10),

          OutlinedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ResultsPage()),
            ),
            icon: const Icon(Icons.list_alt, size: 18),
            label: const Text('Lihat Riwayat Hasil'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _commandChip({
    required String label,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return ActionChip(
      label: Text(
        label,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
      onPressed: (_isCommandLoading || !enabled) ? null : onTap,
      backgroundColor: enabled ? Colors.white : Colors.grey.shade200,
      side: BorderSide(color: Colors.grey.shade300),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }

  Widget _statePill({
    required String label,
    required Color background,
    required Color foreground,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),
    );
  }

  Widget _warningBanner({
    required String message,
    required Color background,
    required Color border,
    required Color foreground,
    required IconData icon,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: foreground),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 12,
                color: foreground,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _heaterColor(String? heaterStatus) {
    switch ((heaterStatus ?? 'OFF').toUpperCase()) {
      case 'ON':
        return Colors.red.shade600;
      case 'HOLD':
        return Colors.orange.shade600;
      default:
        return Colors.grey.shade700;
    }
  }
}
