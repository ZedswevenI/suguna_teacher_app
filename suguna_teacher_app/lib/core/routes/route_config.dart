import 'package:go_router/go_router.dart';
import 'package:suguna_teachers_app/core/routes/app_routes.dart';
import 'package:suguna_teachers_app/modules/home/bindings/home_binding.dart';
import 'package:suguna_teachers_app/modules/home/views/home_view.dart';

class RouteConfig {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        builder: (context, state) {
          HomeBinding().dependencies();
          return const HomeView();
        },
      ),
    ],
  );
}
