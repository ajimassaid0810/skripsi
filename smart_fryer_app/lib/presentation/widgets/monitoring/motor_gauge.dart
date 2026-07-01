import 'package:flutter/material.dart';

class MotorGauge extends StatelessWidget {
  const MotorGauge({
    super.key,
    required this.degree,
  });

  final int degree;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Motor', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 12),
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 96,
                  height: 96,
                  child: CircularProgressIndicator(
                    value: degree / 135,
                    strokeWidth: 10,
                    backgroundColor: const Color(0xFFF1E7DD),
                  ),
                ),
                Text(
                  '$degree°',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
