/// Model hasil penggorengan dari backend Laravel.
class FryerResultModel {
  final int id;
  final String deviceCode;
  final int? fryerLogId;
  final int? presetId;
  final String? presetName;
  final double? finalTemperature;
  final int? durationSeconds;
  final String resultStatus;
  final String? resultNote;
  final String? imagePath;
  final String? imageUrl;
  final String? finishedAt;
  final String? createdAt;

  const FryerResultModel({
    required this.id,
    required this.deviceCode,
    this.fryerLogId,
    this.presetId,
    this.presetName,
    this.finalTemperature,
    this.durationSeconds,
    required this.resultStatus,
    this.resultNote,
    this.imagePath,
    this.imageUrl,
    this.finishedAt,
    this.createdAt,
  });

  factory FryerResultModel.fromJson(Map<String, dynamic> json) {
    return FryerResultModel(
      id: _parseInt(json['id']),
      deviceCode: json['device_code']?.toString() ?? '',
      fryerLogId: _parseIntNullable(json['fryer_log_id']),
      presetId: _parseIntNullable(json['preset_id']),
      presetName: json['preset_name']?.toString(),
      finalTemperature: _parseDouble(json['final_temperature']),
      durationSeconds: _parseIntNullable(json['duration_seconds']),
      resultStatus: json['result_status']?.toString() ?? '',
      resultNote: json['result_note']?.toString() ?? json['operator_note']?.toString(),
      imagePath: json['image_path']?.toString(),
      imageUrl: json['image_url']?.toString() ?? json['result_photo_url']?.toString(),
      finishedAt: json['finished_at']?.toString() ?? json['fried_at']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }

  /// Bangun URL gambar dari baseUrl jika image_url tidak tersedia
  String? buildImageUrl(String baseUrl) {
    if (imageUrl != null && imageUrl!.startsWith('http')) return imageUrl;
    if (imagePath != null && imagePath!.isNotEmpty) {
      return '$baseUrl/storage/$imagePath';
    }
    return null;
  }

  /// Label tampilan status
  String get statusLabel => switch (resultStatus) {
        'baik' => 'Baik',
        'kurang_baik' => 'Kurang Baik',
        'gosong' => 'Gosong',
        'gagal' => 'Gagal',
        _ => resultStatus,
      };

  static double? _parseDouble(dynamic val) {
    if (val == null) return null;
    if (val is double) return val;
    if (val is int) return val.toDouble();
    return double.tryParse(val.toString());
  }

  static int _parseInt(dynamic val) {
    if (val == null) return 0;
    if (val is int) return val;
    return int.tryParse(val.toString()) ?? 0;
  }

  static int? _parseIntNullable(dynamic val) {
    if (val == null) return null;
    if (val is int) return val;
    return int.tryParse(val.toString());
  }
}
