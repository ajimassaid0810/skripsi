import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/monitoring_model.dart';
import '../services/app_preferences.dart';
import '../services/fryer_service.dart';
import '../widgets/primary_button.dart';
import 'results_page.dart';

class UploadResultPage extends StatefulWidget {
  final MonitoringModel monitoring;

  const UploadResultPage({super.key, required this.monitoring});

  @override
  State<UploadResultPage> createState() => _UploadResultPageState();
}

class _UploadResultPageState extends State<UploadResultPage> {
  final _noteController = TextEditingController();
  File? _imageFile;
  String? _selectedStatus;
  bool _isUploading = false;

  static const _statuses = [
    ('baik', 'Baik'),
    ('kurang_baik', 'Kurang Baik'),
    ('gosong', 'Gosong'),
    ('gagal', 'Gagal'),
  ];

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1920,
      );
      if (picked != null && mounted) {
        setState(() => _imageFile = File(picked.path));
      }
    } catch (e) {
      _showSnack('Tidak dapat membuka ${source == ImageSource.camera ? 'kamera' : 'galeri'}: $e');
    }
  }

  Future<void> _upload() async {
    if (_imageFile == null) {
      _showSnack('Pilih foto terlebih dahulu.');
      return;
    }
    if (_selectedStatus == null) {
      _showSnack('Pilih status hasil terlebih dahulu.');
      return;
    }

    final m = widget.monitoring;
    if (!m.isFinished) {
      _showSnack('Proses belum selesai. Upload hanya setelah status SELESAI.');
      return;
    }

    setState(() => _isUploading = true);

    try {
      final baseUrl = await AppPreferences.getBaseUrl();

      await FryerService.uploadResult(
        baseUrl: baseUrl,
        deviceCode: m.deviceCode,
        fryerLogId: m.logId,
        presetId: m.presetId,
        presetName: m.presetName,
        finalTemperature: m.temperature,
        durationSeconds: m.durationSeconds,
        resultStatus: _selectedStatus!,
        resultNote: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
        imageFile: _imageFile!,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Hasil berhasil diupload!'),
            backgroundColor: Colors.green,
          ),
        );
        // Arahkan ke ResultsPage
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const ResultsPage()),
          (route) => route.isFirst,
        );
      }
    } on FryerServiceException catch (e) {
      if (mounted) _showSnack(e.message);
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red.shade600),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.monitoring;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        title: const Text('Upload Hasil Penggorengan'),
        backgroundColor: const Color(0xFF1A2035),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Info proses ───────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Proses Selesai',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Colors.green),
                  ),
                  const SizedBox(height: 6),
                  _infoRow('Device', m.deviceCode),
                  _infoRow('Preset', m.presetName ?? '—'),
                  _infoRow(
                    'Suhu Akhir',
                    m.temperature != null ? '${m.temperature!.toStringAsFixed(1)}°C' : '—',
                  ),
                  _infoRow('Update', m.updatedAt ?? '—'),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ─── Foto ──────────────────────────────────────
            const Text('Foto Hasil', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            const SizedBox(height: 8),
            _buildImagePicker(),
            const SizedBox(height: 20),

            // ─── Status hasil ─────────────────────────────
            const Text('Status Hasil *', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedStatus,
                  hint: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text('Pilih status hasil…'),
                  ),
                  isExpanded: true,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  borderRadius: BorderRadius.circular(10),
                  items: _statuses
                      .map((s) => DropdownMenuItem(
                            value: s.$1,
                            child: Text(s.$2),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedStatus = v),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ─── Catatan ───────────────────────────────────
            const Text('Catatan (Opsional)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            const SizedBox(height: 8),
            TextField(
              controller: _noteController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Deskripsi hasil penggorengan…',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ─── Tombol upload ─────────────────────────────
            PrimaryButton(
              label: 'Upload Hasil',
              icon: Icons.upload_rounded,
              isLoading: _isUploading,
              onPressed: _upload,
              color: Colors.teal,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    return Column(
      children: [
        if (_imageFile != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.file(
              _imageFile!,
              width: double.infinity,
              height: 220,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 10),
        ] else
          Container(
            width: double.infinity,
            height: 160,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_photo_alternate_outlined, size: 48, color: Colors.grey.shade400),
                const SizedBox(height: 8),
                Text('Pilih foto dari kamera atau galeri',
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
              ],
            ),
          ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickImage(ImageSource.camera),
                icon: const Icon(Icons.camera_alt, size: 18),
                label: const Text('Kamera'),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickImage(ImageSource.gallery),
                icon: const Icon(Icons.photo_library, size: 18),
                label: const Text('Galeri'),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(
        children: [
          Text('$label: ', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 12))),
        ],
      ),
    );
  }
}
