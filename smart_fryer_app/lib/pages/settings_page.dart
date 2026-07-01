import 'package:flutter/material.dart';

import '../config/api_config.dart';
import '../services/app_preferences.dart';
import '../services/fryer_service.dart';
import '../widgets/primary_button.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _baseUrlController = TextEditingController();
  final _esp32UrlController = TextEditingController();
  final _deviceCodeController = TextEditingController();
  bool _isSaving = false;
  bool _isTesting = false;
  bool _isTestingEsp32 = false;
  String? _testResult;
  String? _esp32TestResult;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  @override
  void dispose() {
    _baseUrlController.dispose();
    _esp32UrlController.dispose();
    _deviceCodeController.dispose();
    super.dispose();
  }

  Future<void> _loadSaved() async {
    _baseUrlController.text = await AppPreferences.getBaseUrl();
    _esp32UrlController.text = await AppPreferences.getEsp32Url();
    _deviceCodeController.text = await AppPreferences.getDeviceCode();
    setState(() {});
  }

  Future<void> _save() async {
    final url = _baseUrlController.text.trim();
    final esp32Url = _esp32UrlController.text.trim();
    final code = _deviceCodeController.text.trim();

    if (url.isEmpty || code.isEmpty) {
      _showSnack('Base URL dan Device Code tidak boleh kosong.', isError: true);
      return;
    }

    setState(() => _isSaving = true);
    await AppPreferences.setBaseUrl(url);
    await AppPreferences.setEsp32Url(esp32Url);
    await AppPreferences.setDeviceCode(code);
    setState(() => _isSaving = false);

    if (mounted) _showSnack('Pengaturan tersimpan.', isError: false);
  }

  Future<void> _testConnection() async {
    await _save();

    setState(() {
      _isTesting = true;
      _testResult = null;
    });

    final result = await FryerService.testConnection(
      baseUrl: _baseUrlController.text.trim(),
      deviceCode: _deviceCodeController.text.trim(),
    );

    if (mounted) {
      setState(() {
        _isTesting = false;
        _testResult = result;
      });
    }
  }

  Future<void> _testEsp32Connection() async {
    if (_esp32UrlController.text.trim().isEmpty) {
      _showSnack('ESP32 Base URL opsional, tapi harus diisi jika ingin test lokal langsung.', isError: true);
      return;
    }

    await _save();

    setState(() {
      _isTestingEsp32 = true;
      _esp32TestResult = null;
    });

    final result = await FryerService.testEsp32Connection(
      esp32BaseUrl: _esp32UrlController.text.trim(),
    );

    if (mounted) {
      setState(() {
        _isTestingEsp32 = false;
        _esp32TestResult = result;
      });
    }
  }

  void _showSnack(String msg, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red.shade600 : Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        title: const Text('Pengaturan'),
        backgroundColor: const Color(0xFF1A2035),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ─── Info koneksi ──────────────────────────────
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Colors.grey.shade200),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Koneksi Backend Laravel',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  const SizedBox(height: 16),

                  // Base URL
                  const Text('Base URL', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _baseUrlController,
                    keyboardType: TextInputType.url,
                    autocorrect: false,
                    decoration: _inputDecoration('Contoh: http://10.0.2.2:8000'),
                  ),
                  const SizedBox(height: 10),

                  const Text('ESP32 Base URL (Opsional)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _esp32UrlController,
                    keyboardType: TextInputType.url,
                    autocorrect: false,
                    decoration: _inputDecoration('Contoh: http://192.168.4.1'),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green.shade100),
                    ),
                    child: Text(
                      'URL ini hanya untuk test lokal langsung ke ESP32. Kontrol utama app sekarang lewat backend.',
                      style: TextStyle(fontSize: 11, color: Colors.green.shade700),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Helper info URL
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Panduan Base URL:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.blue.shade700)),
                        const SizedBox(height: 4),
                        _hintRow('Android Emulator', 'http://10.0.2.2:8000'),
                        _hintRow('HP Fisik (WiFi Router)', 'http://IP-LAPTOP:8000'),
                        _hintRow('Web/Desktop', 'http://localhost:8000'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.wifi, size: 14, color: Colors.orange.shade700),
                            const SizedBox(width: 4),
                            Text(
                              'Mode WiFi ESP32 (Access Point)',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.orange.shade700),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Jika HP terkonek ke WiFi dari ESP32, HP dan laptop berada di jaringan berbeda — Laravel di laptop tidak dapat dijangkau.',
                          style: TextStyle(fontSize: 11, color: Colors.orange.shade800),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Solusi:',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.orange.shade800),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '1. Ubah ESP32 ke mode STA (konek ke WiFi router yang sama dengan laptop).\n'
                          '2. Konek HP ke WiFi router yang sama dengan laptop, bukan ke WiFi ESP32.\n'
                          '3. Set Base URL ke IP laptop (cek via CMD → ipconfig).',
                          style: TextStyle(fontSize: 11, color: Colors.orange.shade800),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Device Code
                  const Text('Device Code', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _deviceCodeController,
                    decoration: _inputDecoration('Contoh: FRYER-001'),
                  ),
                  const SizedBox(height: 20),

                  // Tombol
                  PrimaryButton(
                    label: 'Simpan Pengaturan',
                    icon: Icons.save_rounded,
                    isLoading: _isSaving,
                    onPressed: _save,
                  ),
                  const SizedBox(height: 10),
                  PrimaryButton(
                    label: 'Test Koneksi',
                    icon: Icons.wifi_find_rounded,
                    isLoading: _isTesting,
                    onPressed: _testConnection,
                    color: Colors.teal,
                  ),
                  const SizedBox(height: 10),
                  PrimaryButton(
                    label: 'Test Koneksi ESP32 Lokal',
                    icon: Icons.router_rounded,
                    isLoading: _isTestingEsp32,
                    onPressed: _testEsp32Connection,
                    color: Colors.orange.shade700,
                  ),

                  if (_testResult != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _testResult!.startsWith('Koneksi berhasil')
                            ? Colors.green.shade50
                            : Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _testResult!.startsWith('Koneksi berhasil')
                              ? Colors.green.shade200
                              : Colors.red.shade200,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _testResult!.startsWith('Koneksi berhasil')
                                ? Icons.check_circle_outline
                                : Icons.error_outline,
                            size: 18,
                            color: _testResult!.startsWith('Koneksi berhasil')
                                ? Colors.green
                                : Colors.red,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _testResult!,
                              style: TextStyle(
                                fontSize: 12,
                                color: _testResult!.startsWith('Koneksi berhasil')
                                    ? Colors.green.shade700
                                    : Colors.red.shade700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  if (_esp32TestResult != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _esp32TestResult!.startsWith('Koneksi berhasil')
                            ? Colors.green.shade50
                            : Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _esp32TestResult!.startsWith('Koneksi berhasil')
                              ? Colors.green.shade200
                              : Colors.red.shade200,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _esp32TestResult!.startsWith('Koneksi berhasil')
                                ? Icons.check_circle_outline
                                : Icons.error_outline,
                            size: 18,
                            color: _esp32TestResult!.startsWith('Koneksi berhasil')
                                ? Colors.green
                                : Colors.red,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _esp32TestResult!,
                              style: TextStyle(
                                fontSize: 12,
                                color: _esp32TestResult!.startsWith('Koneksi berhasil')
                                    ? Colors.green.shade700
                                    : Colors.red.shade700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ─── Info aplikasi ─────────────────────────────
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Colors.grey.shade200),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Tentang Aplikasi', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  const SizedBox(height: 12),
                  const _AppInfoRow(label: 'Aplikasi', value: 'Smart Fryer Mobile'),
                  const _AppInfoRow(label: 'Versi', value: '1.0.0'),
                  const _AppInfoRow(label: 'Default Device', value: ApiConfig.defaultDeviceCode),
                  const _AppInfoRow(label: 'Motor Mode', value: 'OFF / LOW / MEDIUM / HIGH'),
                  const _AppInfoRow(
                    label: 'Deskripsi',
                    value: 'Monitoring penggorengan dan sinkronisasi setup motor preset dari backend Laravel.',
                  ),
                ],
              ),
            ),
          ),

          // ─── Reset default ─────────────────────────────
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () async {
              _baseUrlController.text = ApiConfig.defaultBaseUrl;
              _esp32UrlController.text = ApiConfig.defaultEsp32Url;
              _deviceCodeController.text = ApiConfig.defaultDeviceCode;
              await AppPreferences.setBaseUrl(ApiConfig.defaultBaseUrl);
              await AppPreferences.setEsp32Url(ApiConfig.defaultEsp32Url);
              await AppPreferences.setDeviceCode(ApiConfig.defaultDeviceCode);
              if (mounted) _showSnack('Reset ke pengaturan default.', isError: false);
            },
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 44),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Reset ke Default'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF1A2035)),
      ),
    );
  }

  Widget _hintRow(String env, String url) {
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        children: [
          Text('• $env: ', style: TextStyle(fontSize: 11, color: Colors.blue.shade600)),
          Text(url, style: TextStyle(fontSize: 11, color: Colors.blue.shade800, fontFamily: 'monospace')),
        ],
      ),
    );
  }
}

class _AppInfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _AppInfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade500, fontWeight: FontWeight.w500)),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}
