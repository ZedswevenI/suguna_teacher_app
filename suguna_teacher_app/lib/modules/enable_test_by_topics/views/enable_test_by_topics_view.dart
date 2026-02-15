import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/routes/app_routes.dart';
import 'package:suguna_teachers_app/core/routes/route_config.dart';
import 'package:suguna_teachers_app/core/widgets/app_app_bar.dart';
import 'package:suguna_teachers_app/modules/enable_test_by_topics/controllers/enable_test_by_topics_controller.dart';
import 'package:suguna_teachers_app/modules/enable_test_by_topics/widgets/enable_test_by_topics_content.dart';

class EnableTestByTopicsView extends StatelessWidget {
  const EnableTestByTopicsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppAppBar(
        title: 'Enable Test by Topics',
      ),
      body: const EnableTestByTopicsContent(),
    );
  }
}
