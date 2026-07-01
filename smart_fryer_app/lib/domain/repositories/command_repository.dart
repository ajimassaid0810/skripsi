abstract class CommandRepository {
  Future<void> sendInitialize();
  Future<void> sendStart();
  Future<void> sendFinishConfirm();
  Future<void> sendEnterStandby();
  Future<void> sendEmergencyStop();
  Future<void> sendSetMotorDegree(int degree);
}
