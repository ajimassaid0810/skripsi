import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/ws_connection_status.dart';
import '../../domain/entities/fryer_workflow.dart';
import '../../domain/entities/monitoring_snapshot.dart';
import 'monitoring_provider.dart';

class MonitoringUiState {
  const MonitoringUiState({
    required this.snapshot,
    required this.wsStatus,
    required this.lastUpdateAt,
    required this.workflow,
    required this.packetCount,
    required this.duplicateCount,
  });

  factory MonitoringUiState.initial() {
    return MonitoringUiState(
      snapshot: null,
      wsStatus: WsConnectionStatus.connecting,
      lastUpdateAt: null,
      workflow: FryerWorkflow.evaluate(
        snapshot: null,
        wsStatus: WsConnectionStatus.connecting,
        lastUpdateAt: null,
      ),
      packetCount: 0,
      duplicateCount: 0,
    );
  }

  final MonitoringSnapshot? snapshot;
  final WsConnectionStatus wsStatus;
  final DateTime? lastUpdateAt;
  final FryerWorkflow workflow;
  final int packetCount;
  final int duplicateCount;

  bool get hasSnapshot => snapshot != null;
  bool get isStale =>
      lastUpdateAt == null ||
      DateTime.now().difference(lastUpdateAt!) > const Duration(seconds: 5);

  MonitoringUiState copyWith({
    MonitoringSnapshot? snapshot,
    bool clearSnapshot = false,
    WsConnectionStatus? wsStatus,
    DateTime? lastUpdateAt,
    FryerWorkflow? workflow,
    int? packetCount,
    int? duplicateCount,
  }) {
    return MonitoringUiState(
      snapshot: clearSnapshot ? null : snapshot ?? this.snapshot,
      wsStatus: wsStatus ?? this.wsStatus,
      lastUpdateAt: lastUpdateAt ?? this.lastUpdateAt,
      workflow: workflow ?? this.workflow,
      packetCount: packetCount ?? this.packetCount,
      duplicateCount: duplicateCount ?? this.duplicateCount,
    );
  }
}

class MonitoringUiNotifier extends StateNotifier<MonitoringUiState> {
  MonitoringUiNotifier() : super(MonitoringUiState.initial());

  String? _lastPacketHash;
  DateTime? _lastAcceptedAt;

  void updateStatus(WsConnectionStatus status) {
    final workflow = FryerWorkflow.evaluate(
      snapshot: state.snapshot,
      wsStatus: status,
      lastUpdateAt: state.lastUpdateAt,
    );
    state = state.copyWith(wsStatus: status, workflow: workflow);
  }

  void updateSnapshot(MonitoringSnapshot snapshot) {
    final hash = _packetHash(snapshot);
    final now = DateTime.now();

    if (hash == _lastPacketHash &&
        _lastAcceptedAt != null &&
        now.difference(_lastAcceptedAt!) < const Duration(milliseconds: 700)) {
      state = state.copyWith(duplicateCount: state.duplicateCount + 1);
      return;
    }

    _lastPacketHash = hash;
    _lastAcceptedAt = now;

    final workflow = FryerWorkflow.evaluate(
      snapshot: snapshot,
      wsStatus: state.wsStatus,
      lastUpdateAt: now,
    );

    state = state.copyWith(
      snapshot: snapshot,
      lastUpdateAt: now,
      workflow: workflow,
      packetCount: state.packetCount + 1,
    );
  }

  String _packetHash(MonitoringSnapshot snapshot) {
    return [
      snapshot.currentState,
      snapshot.currentTemperature.toStringAsFixed(1),
      snapshot.timerRemaining,
      snapshot.heaterStatus,
      snapshot.waitingConfirmation,
      snapshot.processActive,
      snapshot.lastErrorCode,
    ].join('|');
  }
}

final monitoringUiProvider =
    StateNotifierProvider.autoDispose<MonitoringUiNotifier, MonitoringUiState>((
      ref,
    ) {
      final notifier = MonitoringUiNotifier();

      ref.listen(wsStatusProvider, (previous, next) {
        final status = next.asData?.value;
        if (status != null) notifier.updateStatus(status);
      });

      ref.listen(monitoringSnapshotProvider, (previous, next) {
        final snapshot = next.asData?.value;
        if (snapshot != null) notifier.updateSnapshot(snapshot);
      });

      return notifier;
    });
