import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/widgets/app_app_bar.dart';
import 'package:suguna_teachers_app/modules/topics_list/controllers/topics_list_controller.dart';
import 'package:suguna_teachers_app/modules/topics_list/widgets/topics_list_content.dart';

class TopicsListView extends GetView<TopicsListController> {
  const TopicsListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(title: 'Topics List'),
      body: const TopicsListContent(),
    );
  }
}
