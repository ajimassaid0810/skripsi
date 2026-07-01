import 'package:flutter/material.dart';

import '../../../core/constants/device_state.dart';

class WorkflowStepper extends StatelessWidget {
  const WorkflowStepper({
    super.key,
    required this.currentState,
  });

  final String currentState;

  static const _steps = [
    DeviceState.idle,
    DeviceState.preheating,
    DeviceState.ready,
    DeviceState.cooking,
    DeviceState.waitingConfirmation,
    DeviceState.finished,
  ];

  @override
  Widget build(BuildContext context) {
    final currentIndex = _steps.contains(currentState)
        ? _steps.indexOf(currentState)
        : _steps.indexWhere((step) => step == DeviceState.finished);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Workflow', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(_steps.length, (index) {
              final step = _steps[index];
              final isDone = currentIndex > index;
              final isActive = step == currentState;
              final isError = currentState == DeviceState.error &&
                  index == (currentIndex < 0 ? 0 : currentIndex);

              return Expanded(
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: isError
                              ? Colors.red
                              : isActive
                                  ? const Color(0xFF9C3D1D)
                                  : isDone
                                      ? Colors.green
                                      : const Color(0xFFE7DED5),
                          child: Icon(
                            isError
                                ? Icons.error
                                : isDone
                                    ? Icons.check
                                    : Icons.circle,
                            size: 14,
                            color: Colors.white,
                          ),
                        ),
                        if (index < _steps.length - 1)
                          Expanded(
                            child: Container(
                              height: 4,
                              color: isDone
                                  ? Colors.green
                                  : const Color(0xFFE7DED5),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      step.replaceAll('_', '\n'),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
