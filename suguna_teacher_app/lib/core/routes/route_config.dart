import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:suguna_teachers_app/core/routes/app_routes.dart';
import 'package:suguna_teachers_app/core/services/auth_service.dart';
import 'package:suguna_teachers_app/main.dart';
import 'package:suguna_teachers_app/modules/assignment_control/views/assignment_control_view.dart';
import 'package:suguna_teachers_app/modules/assignment_control/views/assignment_topic_view.dart';
import 'package:suguna_teachers_app/modules/chats/chat_conversation_ui.dart';
import 'package:suguna_teachers_app/modules/home/bindings/home_binding.dart';
import 'package:suguna_teachers_app/modules/home/views/home_view.dart';
import 'package:suguna_teachers_app/core/models/task_model.dart';
import 'package:suguna_teachers_app/modules/my_tasks/tasks_list_screen.dart';
import 'package:suguna_teachers_app/modules/my_tasks/views/task_detail_view.dart';
import 'package:suguna_teachers_app/modules/student_profile/bindings/student_profile_binding.dart';
import 'package:suguna_teachers_app/modules/student_profile/views/student_profile_view.dart';
import 'package:suguna_teachers_app/modules/timetable/bindings/timetable_binding.dart';
import 'package:suguna_teachers_app/modules/timetable/views/timetable_view.dart';
import 'package:suguna_teachers_app/modules/batch_control/bindings/batch_control_binding.dart';
import 'package:suguna_teachers_app/modules/batch_control/views/batch_control_view.dart';
import 'package:suguna_teachers_app/modules/student_performance_report/bindings/student_performance_report_binding.dart';
import 'package:suguna_teachers_app/modules/student_performance_report/controllers/student_performance_report_controller.dart';
import 'package:suguna_teachers_app/modules/student_performance_report/views/student_performance_report_view.dart';
import 'package:suguna_teachers_app/modules/batch_performance_report/bindings/batch_performance_report_binding.dart';
import 'package:suguna_teachers_app/modules/batch_performance_report/controllers/batch_performance_report_controller.dart';
import 'package:suguna_teachers_app/modules/batch_performance_report/views/batch_performance_report_view.dart';
import 'package:suguna_teachers_app/modules/assignment_control/bindings/assignment_control_binding.dart';
import 'package:suguna_teachers_app/modules/topics_list/bindings/topics_list_binding.dart';
import 'package:suguna_teachers_app/modules/topics_list/views/topics_list_view.dart';
import 'package:suguna_teachers_app/modules/enable_test_by_topics/bindings/enable_test_by_topics_binding.dart';
import 'package:suguna_teachers_app/modules/enable_test_by_topics/views/enable_test_by_topics_view.dart';
import 'package:suguna_teachers_app/modules/phase_plan/bindings/phase_plan_binding.dart';
import 'package:suguna_teachers_app/modules/phase_plan/controllers/phase_plan_controller.dart';
import 'package:suguna_teachers_app/modules/phase_plan/views/phase_plan_view.dart';
import 'package:suguna_teachers_app/modules/my_library/bindings/my_library_binding.dart';
import 'package:suguna_teachers_app/modules/my_library/controllers/my_library_controller.dart';
import 'package:suguna_teachers_app/modules/my_library/views/my_library_view.dart';
import 'package:suguna_teachers_app/modules/my_library/views/library_material_detail_view.dart';
import 'package:suguna_teachers_app/core/models/library_material_model.dart';
import 'package:suguna_teachers_app/modules/attendance/bindings/attendance_binding.dart';
import 'package:suguna_teachers_app/modules/attendance/controllers/attendance_controller.dart';
import 'package:suguna_teachers_app/modules/attendance/views/attendance_view.dart';
import 'package:suguna_teachers_app/modules/school_attendance/bindings/school_attendance_binding.dart';
import 'package:suguna_teachers_app/modules/school_attendance/controllers/school_attendance_list_controller.dart';
import 'package:suguna_teachers_app/modules/school_attendance/controllers/school_attendance_mark_controller.dart';
import 'package:suguna_teachers_app/modules/school_attendance/views/school_attendance_mark_view.dart';
import 'package:suguna_teachers_app/modules/school_attendance/views/school_attendance_view.dart';
import 'package:suguna_teachers_app/modules/login/bindings/login_binding.dart';
import 'package:suguna_teachers_app/modules/login/views/login_view.dart';

import '../../modules/chats/chat_screen.dart';

class RouteConfig {
  static final AuthService _authService = AuthService();

  static String _getInitialLocation() {
    return _authService.isAuthenticated() ? AppRoutes.home : AppRoutes.login;
  }

  static final GoRouter router = GoRouter(
    initialLocation: _getInitialLocation(),
    navigatorKey: navigatorKey,
    redirect: (context, state) {
      final isAuthenticated = _authService.isAuthenticated();
      final isLoginRoute = state.matchedLocation == AppRoutes.login;

      // If user is authenticated and trying to access login, redirect to home
      if (isAuthenticated && isLoginRoute) {
        return AppRoutes.home;
      }

      // If user is not authenticated and trying to access protected routes, redirect to login
      if (!isAuthenticated && !isLoginRoute) {
        return AppRoutes.login;
      }

      // No redirect needed
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (context, state) {
          LoginBinding().dependencies();
          return const LoginView();
        },
      ),
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        builder: (context, state) {
          HomeBinding().dependencies();
          return const HomeView();
        },
      ),
      GoRoute(
        path: AppRoutes.timetable,
        name: 'timetable',
        builder: (context, state) {
          TimetableBinding().dependencies();
          return const TimetableView();
        },
      ),
      GoRoute(
        path: AppRoutes.batchControl,
        name: 'batchControl',
        builder: (context, state) {
          BatchControlBinding().dependencies();
          return const BatchControlView();
        },
      ),
      GoRoute(
        path: AppRoutes.studentPerformanceReport,
        name: 'studentPerformanceReport',
        builder: (context, state) {
          Get.delete<StudentPerformanceReportController>(force: true);
          StudentPerformanceReportBinding().dependencies();
          return const StudentPerformanceReportView();
        },
      ),
      GoRoute(
        path: AppRoutes.batchPerformanceReport,
        name: 'batchPerformanceReport',
        builder: (context, state) {
          Get.delete<BatchPerformanceReportController>(force: true);
          BatchPerformanceReportBinding().dependencies();
          return const BatchPerformanceReportView();
        },
      ),
      GoRoute(
        path: AppRoutes.assignmentControl,
        name: 'assignmentControl',
        builder: (context, state) {
          AssignmentControlBinding().dependencies();
          return const AssignmentControlView();
        },
      ),
      GoRoute(
        path: AppRoutes.assignmentTopics,
        name: 'assignmentTopic',
        builder: (context, state) {
          return const AssignmentTopicView();
        },
      ),
      GoRoute(
        path: AppRoutes.topicsList,
        name: 'topicsList',
        builder: (context, state) {
          // TopicsListBinding().dependencies();
          return const TopicsListView();
        },
      ),
      GoRoute(
        path: AppRoutes.enableTestByTopics,
        name: 'enableTestByTopics',
        builder: (context, state) {
          EnableTestByTopicsBinding().dependencies();
          return const EnableTestByTopicsView();
        },
      ),
      GoRoute(
        path: AppRoutes.phasePlan,
        name: 'phasePlan',
        builder: (context, state) {
          Get.delete<PhasePlanController>(force: true);
          PhasePlanBinding().dependencies();
          return const PhasePlanView();
        },
      ),
      GoRoute(
        path: AppRoutes.myLibrary,
        name: 'myLibrary',
        builder: (context, state) {
          Get.delete<MyLibraryController>(force: true);
          MyLibraryBinding().dependencies();
          return const MyLibraryView();
        },
      ),
      GoRoute(
        path: AppRoutes.libraryDetail,
        name: 'libraryDetail',
        builder: (context, state) {
          final material = state.extra as LibraryMaterialModel;
          return LibraryMaterialDetailView(material: material);
        },
      ),
      GoRoute(
        path: AppRoutes.attendance,
        name: 'attendance',
        builder: (context, state) {
          Get.delete<AttendanceController>(force: true);
          AttendanceBinding().dependencies();
          return const AttendanceView();
        },
      ),
      GoRoute(
        path: AppRoutes.schoolAttendance,
        name: 'schoolAttendance',
        builder: (context, state) {
          Get.delete<SchoolAttendanceListController>(force: true);
          SchoolAttendanceBinding().dependencies();
          return const SchoolAttendanceView();
        },
      ),
      GoRoute(
        path: AppRoutes.schoolAttendanceMark,
        name: 'schoolAttendanceMark',
        builder: (context, state) {
          final extra = (state.extra as Map<String, dynamic>?) ?? {};
          Get.delete<SchoolAttendanceMarkController>(force: true);
          Get.put(
            SchoolAttendanceMarkController(
              batchCode: (extra['batchCode'] ?? '').toString(),
              batchName: (extra['batchName'] ?? '').toString(),
              batchId: (extra['batchId'] ?? '').toString(),
              section: (extra['section'] ?? '').toString(),
              classNo: (extra['classNo'] ?? '').toString(),
              date: (extra['date'] is int)
                  ? extra['date'] as int
                  : int.tryParse('${extra['date'] ?? 0}') ?? 0,
              dateLabel: (extra['dateLabel'] ?? '').toString(),
            ),
          );
          return const SchoolAttendanceMarkView();
        },
      ),
      GoRoute(
        path: AppRoutes.studentProfile,
        name: 'studentProfile',
        builder: (context, state) {
          StudentProfileBinding().dependencies();
          return const StudentProfileView();
        },
      ),
      GoRoute(
        path: AppRoutes.tasksList,
        name: 'taskList',
        builder: (context, state) {
          return const TasksListScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.taskDetail,
        name: 'taskDetail',
        builder: (context, state) {
          final task = state.extra as Task;
          return TaskDetailView(task: task);
        },
      ),
      GoRoute(
        path: AppRoutes.chats,
        name: 'chats',
        builder: (context, state) {
          return const ChatHomeView();
        },
      ),
      GoRoute(
        path: AppRoutes.chatView,
        name: 'conversations',
        builder: (context, state) {
          return const ChatConversationUi();
        },
      ),
    ],
  );
}
