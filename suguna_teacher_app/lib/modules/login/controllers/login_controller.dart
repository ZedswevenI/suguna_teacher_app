import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/routes/app_routes.dart';
import 'package:suguna_teachers_app/core/routes/route_config.dart';
import 'package:suguna_teachers_app/core/services/auth_service.dart';
import 'package:suguna_teachers_app/modules/components/app_snackbar.dart';

class LoginController extends GetxController {
  final AuthService _authService = AuthService();

  final emailController = TextEditingController(text: kDebugMode ? 'velliyangiri.n@z7i.com' : '');
  final passwordController = TextEditingController(text:  kDebugMode ?  'Welcome@123' : '');
  final formKey = GlobalKey<FormState>();

  var isLoading = false.obs;
  var obscurePassword = true.obs;


  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  Future<void> login() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    isLoading.value = true;

    try {
      final response = await _authService.login(
        email: emailController.text.trim(),
        password: passwordController.text,
      );


      if (response['status'] == true) {
        if(!kDebugMode) {
          if(response['data']['roleLevel'] != 'L4') {
            AppSnackbar.show('You are not authorized to login',type: SnackType.error);
            return;
          }
        }
        AppSnackbar.show(response['message'] ?? 'Login successful');
        // Navigate to home using GoRouter
        RouteConfig.router.go(AppRoutes.home);
      } else {
        throw Exception(response['message'] ?? 'Login failed');
      }
    } catch (e) {
      AppSnackbar.show(e.toString().replaceAll('Exception: ', ''),type: SnackType.error);

    } finally {
      isLoading.value = false;
    }
  }

  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your email';
    }
    if (!GetUtils.isEmail(value)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
