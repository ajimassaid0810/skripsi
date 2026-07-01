import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';

abstract class OperatorAlertService {
  Future<void> update({required bool shouldAlert});
  Future<void> dispose();
}

class ForegroundOperatorAlertService implements OperatorAlertService {
  ForegroundOperatorAlertService()
    : _player = AudioPlayer(),
      _tone = _buildToneBytes();

  final AudioPlayer _player;
  final Uint8List _tone;
  Timer? _timer;
  bool _isPulsing = false;

  @override
  Future<void> update({required bool shouldAlert}) async {
    if (shouldAlert) {
      _timer ??= Timer.periodic(const Duration(seconds: 2), (_) => _pulse());
      await _pulse();
      return;
    }

    _timer?.cancel();
    _timer = null;
    await _player.stop();
  }

  Future<void> _pulse() async {
    if (_isPulsing) return;
    _isPulsing = true;

    try {
      await SystemSound.play(SystemSoundType.alert);
      await _player.play(BytesSource(_tone));
      if (await Vibration.hasVibrator()) {
        await Vibration.vibrate(duration: 300, amplitude: 180);
      }
    } finally {
      _isPulsing = false;
    }
  }

  @override
  Future<void> dispose() async {
    _timer?.cancel();
    await _player.dispose();
  }

  static Uint8List _buildToneBytes() {
    const sampleRate = 16000;
    const durationMs = 180;
    const samples = sampleRate * durationMs ~/ 1000;
    final dataSize = samples * 2;
    final bytes = BytesBuilder();

    void writeString(String value) {
      bytes.add(value.codeUnits);
    }

    void writeInt32(int value) {
      final bd = ByteData(4)..setUint32(0, value, Endian.little);
      bytes.add(bd.buffer.asUint8List());
    }

    void writeInt16(int value) {
      final bd = ByteData(2)..setUint16(0, value, Endian.little);
      bytes.add(bd.buffer.asUint8List());
    }

    writeString('RIFF');
    writeInt32(36 + dataSize);
    writeString('WAVE');
    writeString('fmt ');
    writeInt32(16);
    writeInt16(1);
    writeInt16(1);
    writeInt32(sampleRate);
    writeInt32(sampleRate * 2);
    writeInt16(2);
    writeInt16(16);
    writeString('data');
    writeInt32(dataSize);

    for (var i = 0; i < samples; i++) {
      final sample = (sin(2 * pi * 880 * i / sampleRate) * 15000).round();
      final bd = ByteData(2)..setInt16(0, sample, Endian.little);
      bytes.add(bd.buffer.asUint8List());
    }

    return bytes.toBytes();
  }
}
