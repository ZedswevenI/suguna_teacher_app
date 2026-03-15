import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:suguna_teachers_app/core/routes/app_routes.dart';
import 'package:suguna_teachers_app/core/widgets/app_app_bar.dart';
import 'package:suguna_teachers_app/modules/attendance/controllers/attendance_controller.dart';
import 'package:suguna_teachers_app/modules/attendance/widgets/attendance_content.dart';

class AttendanceView extends GetView<AttendanceController> {
  const AttendanceView({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadAttendance();
    });
    return Scaffold(
      appBar: AppAppBar(
        title: 'Attendance',
        onBackPressed: () {
          // Try to pop, if that fails, navigate to timetable
          if (context.canPop()) {
            context.pop();
          } else {
            context.go(AppRoutes.timetable);
          }
        },
      ),
      body: const AttendanceContent(),
    );
  }
}
