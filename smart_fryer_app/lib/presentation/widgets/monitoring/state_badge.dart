import 'package:flutter/material.dart';

import '../../../core/constants/device_state.dart';

class StateBadge extends StatelessWidget {
  const StateBadge({
    super.key,
    required this.state,
  });

  final String state;

  @override
  Widget build(BuildContext context) {
    final theme = _themeForState(state);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.92, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeInOut,
      builder: (context, scale, child) {
        return Transform.scale(scale: theme.animated ? scale : 1, child: child);
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        decoration: BoxDecoration(
          color: theme.background,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          state,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: theme.foreground,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.4,
            fontSize: 18,
          ),
        ),
      ),
    );
  }
}

_StateTheme _themeForState(String state) {
  return switch (state) {
    DeviceState.idle => const _StateTheme(
        background: Color(0xFFE0E0E0),
        foreground: Color(0xFF424242),
      ),
    DeviceState.initializing => const _StateTheme(
        background: Color(0xFFD8EEFF),
        foreground: Color(0xFF1565C0),
        animated: true,
      ),
    DeviceState.preheating => const _StateTheme(
        background: Color(0xFFFFE0B2),
        foreground: Color(0xFFEF6C00),
        animated: true,
      ),
    DeviceState.ready => const _StateTheme(
        background: Color(0xFFC8E6C9),
        foreground: Color(0xFF1B5E20),
      ),
    DeviceState.cooking => const _StateTheme(
        background: Color(0xFFB9F6CA),
        foreground: Color(0xFF004D40),
        animated: true,
      ),
    DeviceState.waitingConfirmation => const _StateTheme(
        background: Color(0xFFFFF3B0),
        foreground: Color(0xFF8A5A00),
        animated: true,
      ),
    DeviceState.finished => const _StateTheme(
        background: Color(0xFFD4E5FF),
        foreground: Color(0xFF0D47A1),
      ),
    DeviceState.standby => const _StateTheme(
        background: Color(0xFF757575),
        foreground: Colors.white,
      ),
    DeviceState.error => const _StateTheme(
        background: Color(0xFFFFCDD2),
        foreground: Color(0xFFB71C1C),
        animated: true,
      ),
    _ => const _StateTheme(
        background: Color(0xFFE0E0E0),
        foreground: Color(0xFF424242),
      ),
  };
}

class _StateTheme {
  const _StateTheme({
    required this.background,
    required this.foreground,
    this.animated = false,
  });

  final Color background;
  final Color foreground;
  final bool animated;
}
