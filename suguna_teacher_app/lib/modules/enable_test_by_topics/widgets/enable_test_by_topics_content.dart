import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/theme/app_colors.dart';
import 'package:suguna_teachers_app/core/widgets/app_text.dart';
import 'package:suguna_teachers_app/modules/enable_test_by_topics/controllers/enable_test_by_topics_controller.dart';

class EnableTestByTopicsContent extends StatelessWidget {
  const EnableTestByTopicsContent({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder(
        init: EnableTestByTopicsController(),
        builder: (controller){
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: _buildTestsList(controller),
          );
    });
  }

  Widget _buildTestsList(EnableTestByTopicsController controller) {
    return Obx(() {
      if (controller.isLoadingTests.value) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(32.0),
            child: CircularProgressIndicator(),
          ),
        );
      }

      if (controller.tests.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: AppText('No tests found', color: AppColors.textSecondary),
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // AppText(
          //   'Tests List',
          //   style: AppTextStyle.titleLarge,
          //   fontWeight: FontWeight.w600,
          // ),
          // const SizedBox(height: 12),
          ...controller.tests.map((test) {
            return _buildTestCard(test,controller);
          }),
        ],
      );
    });
  }

  Widget _buildTestCard(
      TestModel test,
      EnableTestByTopicsController controller,
      ) {
    return Obx(() {
      final isToggling = controller.togglingTestIds.contains(test.testId);

      return Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // 🔥 Topic
                  AppText(
                    test.topicName,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),

                  const SizedBox(height: 6),

                  // SubTopic
                  AppText(
                    "SubTopic: ${test.subTopicName}",
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),

                  const SizedBox(height: 4),

                  // Topic Code
                  if (test.topicCode != null &&
                      test.topicCode!.isNotEmpty)
                    AppText(
                      "Topic Code: ${test.topicCode}",
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),

                  const SizedBox(height: 6),

                  // Category
                  AppText(
                    "Category: ${test.examCategory}",
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),

                  const SizedBox(height: 4),

                  // SubCategory
                  AppText(
                    "SubCategory: ${test.examSubCategory}",
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),

                  const SizedBox(height: 8),

                  // Test Info Row
                  Row(
                    children: [
                      AppText(
                        "Test No: ${test.testNo}",
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      const SizedBox(width: 12),
                      AppText(
                        "Code: ${test.testCode}",
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }}
