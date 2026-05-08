import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:suguna_teachers_app/main.dart';

enum SnackType { success, error }

class AppSnackbar {
  static void show(
      String message, {
        SnackType type = SnackType.success,
      }) {
    final config = _getConfig(type);

    void present() {
      final ctx = navigatorKey.currentContext;
      if (ctx == null) return;
      final messenger = ScaffoldMessenger.maybeOf(ctx);
      if (messenger == null) return;
      messenger.showSnackBar(
        SnackBar(
          padding: EdgeInsetsGeometry.symmetric(horizontal: 0),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.transparent,
          elevation: 0,
          duration: const Duration(seconds: 3),
          content: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: config.backgroundColor,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(config.icon, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    message,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final phase = WidgetsBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.idle ||
        phase == SchedulerPhase.postFrameCallbacks) {
      present();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => present());
    }
  }

  static _SnackConfig _getConfig(SnackType type) {
    switch (type) {
      case SnackType.success:
        return _SnackConfig(
          backgroundColor: const Color(0xFF16A34A), // Green
          icon: Icons.check_circle_outline,
        );
      case SnackType.error:
        return _SnackConfig(
          backgroundColor: const Color(0xFFDC2626), // Red
          icon: Icons.error_outline,
        );
    }
  }
}

class _SnackConfig {
  final Color backgroundColor;
  final IconData icon;

  _SnackConfig({
    required this.backgroundColor,
    required this.icon,
  });
}