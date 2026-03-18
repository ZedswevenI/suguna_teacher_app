import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/theme/app_colors.dart';
import 'package:suguna_teachers_app/modules/my_library/controllers/my_library_controller.dart';
import 'package:suguna_teachers_app/modules/my_library/widgets/library_list_content.dart';
import 'package:suguna_teachers_app/modules/my_library/widgets/my_library_content.dart';

class MyLibraryView extends GetView<MyLibraryController> {
  const MyLibraryView({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'My Library',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textWhite,
            ),
          ),
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textWhite,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
          ),
          bottom: const TabBar(
            labelColor: AppColors.textWhite,
            unselectedLabelColor: Colors.white60,
            indicatorColor: AppColors.textWhite,
            indicatorWeight: 3,
            tabs: [
              Tab(text: 'Upload'),
              Tab(text: 'Materials'),
            ],
          ),
        ),
        body:  TabBarView(
          children: [
            MyLibraryContent(),
            LibraryListContent(),

          ],
        ),
      ),
    );
  }
}
