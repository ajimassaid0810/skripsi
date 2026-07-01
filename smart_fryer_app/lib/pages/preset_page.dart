import 'package:flutter/material.dart';

import '../models/preset_model.dart';
import '../services/app_preferences.dart';
import '../services/fryer_service.dart';
import '../widgets/loading_view.dart';

class PresetPage extends StatefulWidget {
  const PresetPage({super.key});

  @override
  State<PresetPage> createState() => _PresetPageState();
}

class _PresetPageState extends State<PresetPage> {
  List<PresetModel> _presets = [];
  PresetModel? _activePreset;
  bool _isLoading = true;
  bool _isMutating = false;
  String? _error;
  String _baseUrl = '';
  String _deviceCode = '';

  @override
  void initState() {
    super.initState();
    _loadPresets();
  }

  Future<void> _loadPresets() async {
    setState(() => _isLoading = true);

    try {
      _baseUrl = await AppPreferences.getBaseUrl();
      _deviceCode = await AppPreferences.getDeviceCode();

      final results = await Future.wait([
        FryerService.getPresets(baseUrl: _baseUrl, deviceCode: _deviceCode),
        FryerService.getActivePreset(baseUrl: _baseUrl, deviceCode: _deviceCode),
      ]);

      if (!mounted) return;

      setState(() {
        _presets = results[0] as List<PresetModel>;
        _activePreset = results[1] as PresetModel;
        _isLoading = false;
        _error = null;
      });
    } on FryerServiceException catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _error = e.message;
      });
    }
  }

  Future<void> _openCreateDialog() async {
    final result = await _showPresetDialog();
    if (result == null) return;

    await _runPresetMutation(() async {
      await FryerService.createPreset(
        baseUrl: _baseUrl,
        deviceCode: _deviceCode,
        presetName: result.presetName,
        minTemp: result.minTemp,
        maxTemp: result.maxTemp,
        dangerTemp: result.dangerTemp,
        durationSeconds: result.durationSeconds,
        motorLowStep: result.motorLowStep,
        motorMediumStep: result.motorMediumStep,
        motorHighStep: result.motorHighStep,
      );
    }, successMessage: 'Preset berhasil ditambahkan.');
  }

  Future<void> _openEditDialog(PresetModel preset) async {
    final result = await _showPresetDialog(preset: preset);
    if (result == null) return;

    await _runPresetMutation(() async {
      await FryerService.updatePreset(
        baseUrl: _baseUrl,
        presetId: preset.id,
        deviceCode: _deviceCode,
        presetName: result.presetName,
        minTemp: result.minTemp,
        maxTemp: result.maxTemp,
        dangerTemp: result.dangerTemp,
        durationSeconds: result.durationSeconds,
        motorLowStep: result.motorLowStep,
        motorMediumStep: result.motorMediumStep,
        motorHighStep: result.motorHighStep,
      );
    }, successMessage: 'Preset berhasil diperbarui.');
  }

  Future<void> _setActive(PresetModel preset) async {
    await _runPresetMutation(() async {
      await FryerService.setActivePreset(
        baseUrl: _baseUrl,
        presetId: preset.id,
      );
    }, successMessage: 'Preset aktif berhasil diubah.');
  }

  Future<void> _deletePreset(PresetModel preset) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Preset'),
        content: Text('Hapus preset "${preset.presetName}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await _runPresetMutation(() async {
      await FryerService.deletePreset(
        baseUrl: _baseUrl,
        presetId: preset.id,
      );
    }, successMessage: 'Preset berhasil dihapus.');
  }

  Future<void> _runPresetMutation(
    Future<void> Function() action, {
    required String successMessage,
  }) async {
    setState(() => _isMutating = true);

    try {
      await action();

      if (!mounted) return;
      _showSnack(successMessage, isError: false);
      await _loadPresets();
    } on FryerServiceException catch (e) {
      if (!mounted) return;
      _showSnack(e.message, isError: true);
    } finally {
      if (mounted) {
        setState(() => _isMutating = false);
      }
    }
  }

  Future<_PresetFormResult?> _showPresetDialog({PresetModel? preset}) {
    final nameController = TextEditingController(text: preset?.presetName ?? '');
    final minTempController = TextEditingController(text: '${preset?.minTemp ?? 160}');
    final maxTempController = TextEditingController(text: '${preset?.maxTemp ?? 180}');
    final dangerTempController = TextEditingController(text: '${preset?.dangerTemp ?? 200}');
    final durationController = TextEditingController(text: '${preset?.durationSeconds ?? 300}');
    final lowController = TextEditingController(text: '${preset?.motorLowStep ?? 128}');
    final mediumController = TextEditingController(text: '${preset?.motorMediumStep ?? 256}');
    final highController = TextEditingController(text: '${preset?.motorHighStep ?? 512}');

    return showDialog<_PresetFormResult>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(preset == null ? 'Tambah Preset' : 'Edit Preset'),
        content: SingleChildScrollView(
          child: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _dialogField(nameController, 'Nama Preset'),
                _dialogField(minTempController, 'Suhu Min', isNumber: true),
                _dialogField(maxTempController, 'Suhu Max', isNumber: true),
                _dialogField(dangerTempController, 'Suhu Bahaya', isNumber: true),
                _dialogField(durationController, 'Durasi (detik)', isNumber: true),
                _dialogField(lowController, 'Motor LOW Step', isNumber: true),
                _dialogField(mediumController, 'Motor MEDIUM Step', isNumber: true),
                _dialogField(highController, 'Motor HIGH Step', isNumber: true),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final parsed = _parsePresetForm(
                presetName: nameController.text,
                minTemp: minTempController.text,
                maxTemp: maxTempController.text,
                dangerTemp: dangerTempController.text,
                durationSeconds: durationController.text,
                motorLowStep: lowController.text,
                motorMediumStep: mediumController.text,
                motorHighStep: highController.text,
              );

              if (parsed == null) return;
              Navigator.pop(context, parsed);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  _PresetFormResult? _parsePresetForm({
    required String presetName,
    required String minTemp,
    required String maxTemp,
    required String dangerTemp,
    required String durationSeconds,
    required String motorLowStep,
    required String motorMediumStep,
    required String motorHighStep,
  }) {
    final cleanName = presetName.trim();
    final parsedMin = double.tryParse(minTemp.trim());
    final parsedMax = double.tryParse(maxTemp.trim());
    final parsedDanger = double.tryParse(dangerTemp.trim());
    final parsedDuration = int.tryParse(durationSeconds.trim());
    final parsedLow = int.tryParse(motorLowStep.trim());
    final parsedMedium = int.tryParse(motorMediumStep.trim());
    final parsedHigh = int.tryParse(motorHighStep.trim());

    if (cleanName.isEmpty ||
        parsedMin == null ||
        parsedMax == null ||
        parsedDanger == null ||
        parsedDuration == null ||
        parsedLow == null ||
        parsedMedium == null ||
        parsedHigh == null) {
      _showSnack('Semua field preset wajib diisi dengan format angka yang valid.', isError: true);
      return null;
    }

    if (parsedMax <= parsedMin) {
      _showSnack('Suhu max harus lebih besar dari suhu min.', isError: true);
      return null;
    }

    if (parsedDanger <= parsedMax) {
      _showSnack('Suhu bahaya harus lebih besar dari suhu max.', isError: true);
      return null;
    }

    if (parsedDuration <= 0 || parsedLow <= 0 || parsedMedium <= parsedLow || parsedHigh <= parsedMedium) {
      _showSnack('Step motor harus berurutan LOW < MEDIUM < HIGH dan semua > 0.', isError: true);
      return null;
    }

    return _PresetFormResult(
      presetName: cleanName,
      minTemp: parsedMin,
      maxTemp: parsedMax,
      dangerTemp: parsedDanger,
      durationSeconds: parsedDuration,
      motorLowStep: parsedLow,
      motorMediumStep: parsedMedium,
      motorHighStep: parsedHigh,
    );
  }

  void _showSnack(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade600 : Colors.green,
      ),
    );
  }

  Widget _dialogField(
    TextEditingController controller,
    String label, {
    bool isNumber = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          isDense: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        title: const Text('Preset Penggorengan'),
        backgroundColor: const Color(0xFF1A2035),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add, size: 20),
            onPressed: _isMutating ? null : _openCreateDialog,
          ),
          IconButton(
            icon: const Icon(Icons.refresh, size: 20),
            onPressed: _loadPresets,
          ),
        ],
      ),
      body: _isLoading
          ? const LoadingView(message: 'Memuat preset…')
          : _error != null
              ? ErrorView(message: _error!, onRetry: _loadPresets)
              : RefreshIndicator(
                  onRefresh: _loadPresets,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.blue.shade100),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline, size: 16, color: Colors.blue.shade600),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Preset sekarang bisa ditambah, diubah, dihapus, dan diaktifkan langsung dari app.',
                                style: TextStyle(fontSize: 12, color: Colors.blue.shade700),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (_activePreset != null && _activePreset!.id != 0) ...[
                        _buildSectionHeader('Preset Aktif'),
                        const SizedBox(height: 8),
                        _buildPresetCard(_activePreset!, isActive: true),
                        const SizedBox(height: 16),
                      ],
                      _buildSectionHeader('Semua Preset'),
                      const SizedBox(height: 8),
                      if (_presets.isEmpty)
                        const EmptyView(
                          message: 'Belum ada preset. Tambahkan preset dari tombol plus.',
                          icon: Icons.tune,
                        )
                      else
                        ..._presets.map(
                          (preset) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _buildPresetCard(preset, isActive: preset.isActive),
                          ),
                        ),
                    ],
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isMutating ? null : _openCreateDialog,
        backgroundColor: const Color(0xFF1A2035),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Preset'),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: 13,
        color: Color(0xFF1A2035),
      ),
    );
  }

  Widget _buildPresetCard(PresetModel preset, {bool isActive = false}) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isActive ? Colors.green.shade300 : Colors.grey.shade200,
          width: isActive ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    preset.presetName,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                ),
                if (isActive)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'AKTIF',
                      style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            _presetGrid(preset),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (!isActive)
                  OutlinedButton.icon(
                    onPressed: _isMutating ? null : () => _setActive(preset),
                    icon: const Icon(Icons.check_circle_outline, size: 16),
                    label: const Text('Set Aktif'),
                  ),
                OutlinedButton.icon(
                  onPressed: _isMutating ? null : () => _openEditDialog(preset),
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Edit'),
                ),
                OutlinedButton.icon(
                  onPressed: _isMutating ? null : () => _deletePreset(preset),
                  icon: const Icon(Icons.delete_outline, size: 16),
                  label: const Text('Hapus'),
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red.shade700),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _presetGrid(PresetModel preset) {
    final items = [
      ('Suhu Min', '${preset.minTemp}°C'),
      ('Suhu Max', '${preset.maxTemp}°C'),
      ('Suhu Bahaya', '${preset.dangerTemp}°C'),
      ('Durasi', '${preset.durationSeconds}s'),
      ('Motor LOW', '${preset.motorLowStep} step'),
      ('Motor MED', '${preset.motorMediumStep} step'),
      ('Motor HIGH', '${preset.motorHighStep} step'),
      ('Motor OFF', '0 step'),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items
          .map(
            (item) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.$1,
                    style: TextStyle(fontSize: 10, color: Colors.grey.shade500, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 2),
                  Text(item.$2, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

class _PresetFormResult {
  final String presetName;
  final double minTemp;
  final double maxTemp;
  final double dangerTemp;
  final int durationSeconds;
  final int motorLowStep;
  final int motorMediumStep;
  final int motorHighStep;

  const _PresetFormResult({
    required this.presetName,
    required this.minTemp,
    required this.maxTemp,
    required this.dangerTemp,
    required this.durationSeconds,
    required this.motorLowStep,
    required this.motorMediumStep,
    required this.motorHighStep,
  });
}
