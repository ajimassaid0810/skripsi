import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/operator_alert_service.dart';
import '../../domain/entities/fryer_workflow.dart';
import 'monitoring_ui_provider.dart';
import 'settings_provider.dart';

final operatorAlertServiceProvider = Provider.autoDispose<OperatorAlertService>(
  (ref) {
    final service = ForegroundOperatorAlertService();
    ref.onDispose(service.dispose);
    return service;
  },
);

final operatorAlertCoordinatorProvider = Provider.autoDispose<void>((ref) {
  ref.listen(monitoringUiProvider, (previous, next) async {
    final isForeground = ref.read(appLifecycleProvider);
    final service = ref.read(operatorAlertServiceProvider);
    final phase = next.workflow.phase;
    final shouldAlert =
        isForeground &&
        (phase == FryerWorkflowPhase.finished ||
            phase == FryerWorkflowPhase.overheat ||
            phase == FryerWorkflowPhase.systemError ||
            phase == FryerWorkflowPhase.sensorError);

    await service.update(shouldAlert: shouldAlert);
  });
});
