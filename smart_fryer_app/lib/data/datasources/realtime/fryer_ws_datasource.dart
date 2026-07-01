import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../../../core/config/app_config.dart';
import '../../../core/config/app_settings.dart';
import '../../../core/network/ws_connection_status.dart';
import '../../dto/monitoring_dto.dart';
import '../../../domain/entities/monitoring_snapshot.dart';

class FryerWsDatasource {
  FryerWsDatasource({required AppSettings Function() settings})
    : _settings = settings;

  final AppSettings Function() _settings;
  final _snapshotController = StreamController<MonitoringSnapshot>.broadcast();
  final _statusController = StreamController<WsConnectionStatus>.broadcast();

  WebSocketChannel? _channel;
  StreamSubscription? _subscription;
  Timer? _reconnectTimer;
  bool _manualDisconnect = false;
  int _connectionRequests = 0;
  int _connectionAttempt = 0;
  int _candidateIndex = 0;
  MonitoringSnapshot? _lastSnapshot;
  String? _connectedUrl;

  static const _connectionTimeout = Duration(seconds: 3);
  static const _reconnectDelay = Duration(seconds: 2);

  Stream<MonitoringSnapshot> get snapshotStream => _snapshotController.stream;
  Stream<WsConnectionStatus> get statusStream => _statusController.stream;
  MonitoringSnapshot? get lastSnapshot => _lastSnapshot;

  void connect() {
    _connectionRequests++;
    _open();
  }

  void reconnect() {
    if (_connectionRequests == 0) {
      _connectedUrl = null;
      _candidateIndex = 0;
      return;
    }

    _candidateIndex = 0;
    _open(force: true);
  }

  void _open({bool force = false}) {
    if (_connectionRequests == 0) return;

    final candidates = _candidateUrls();
    final wsUrl = candidates[_candidateIndex % candidates.length];
    if (!force && _connectedUrl == wsUrl && _channel != null) {
      return;
    }

    final attempt = ++_connectionAttempt;
    _manualDisconnect = false;
    _connectedUrl = wsUrl;
    _reconnectTimer?.cancel();
    _subscription?.cancel();
    _channel?.sink.close();
    _emitStatus(WsConnectionStatus.connecting);

    try {
      final channel = WebSocketChannel.connect(Uri.parse(wsUrl));
      _channel = channel;
      _subscription = channel.stream.listen(
        (event) {
          if (attempt != _connectionAttempt) return;
          try {
            final json = jsonDecode(event as String) as Map<String, dynamic>;
            final snapshot = MonitoringDto.fromJson(json).toEntity();
            _lastSnapshot = snapshot;
            _snapshotController.add(snapshot);
            _emitStatus(WsConnectionStatus.connected);
          } catch (_) {
            _emitStatus(WsConnectionStatus.error);
          }
        },
        onError: (_) {
          if (attempt != _connectionAttempt) return;
          _emitStatus(WsConnectionStatus.error);
          _scheduleReconnect(tryNextCandidate: true);
        },
        onDone: () {
          if (attempt != _connectionAttempt) return;
          if (_manualDisconnect) {
            _emitStatus(WsConnectionStatus.disconnected);
          } else {
            _emitStatus(WsConnectionStatus.error);
            _scheduleReconnect(tryNextCandidate: true);
          }
        },
        cancelOnError: false,
      );
      unawaited(
        channel.ready
            .timeout(_connectionTimeout)
            .then((_) {
              if (attempt == _connectionAttempt) {
                _emitStatus(WsConnectionStatus.connected);
              }
            })
            .catchError((_) {
              if (attempt != _connectionAttempt || _manualDisconnect) return;
              _emitStatus(WsConnectionStatus.error);
              _closeConnection();
              _scheduleReconnect(tryNextCandidate: true);
            }),
      );
    } catch (_) {
      _emitStatus(WsConnectionStatus.error);
      _scheduleReconnect(tryNextCandidate: true);
    }
  }

  void disconnect() {
    if (_connectionRequests > 0) {
      _connectionRequests--;
    }

    if (_connectionRequests > 0) return;

    _manualDisconnect = true;
    _closeConnection();
    _candidateIndex = 0;
    _emitStatus(WsConnectionStatus.disconnected);
  }

  void _scheduleReconnect({bool tryNextCandidate = false}) {
    if (_manualDisconnect || _connectionRequests == 0) return;
    _reconnectTimer?.cancel();

    if (tryNextCandidate) {
      final count = _candidateUrls().length;
      _candidateIndex = (_candidateIndex + 1) % count;
    }

    _reconnectTimer = Timer(_reconnectDelay, () => _open(force: true));
  }

  void dispose() {
    _manualDisconnect = true;
    _connectionRequests = 0;
    _closeConnection();
    _snapshotController.close();
    _statusController.close();
  }

  List<String> _candidateUrls() {
    final urls = <String>[];

    void add(String url) {
      if (url.isNotEmpty && !urls.contains(url)) {
        urls.add(url);
      }
    }

    add(_settings().wsUrl);
    add('ws://${AppConfig.defaultEspIp}:${AppConfig.espWsPort}');

    return urls;
  }

  void _closeConnection() {
    _reconnectTimer?.cancel();
    _subscription?.cancel();
    _channel?.sink.close();
    _channel = null;
  }

  void _emitStatus(WsConnectionStatus status) {
    if (!_statusController.isClosed) {
      _statusController.add(status);
    }
  }
}
