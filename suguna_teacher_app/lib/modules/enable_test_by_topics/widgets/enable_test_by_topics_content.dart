import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/theme/app_colors.dart';
import 'package:suguna_teachers_app/core/widgets/app_text.dart';
import 'package:suguna_teachers_app/modules/enable_test_by_topics/controllers/enable_test_by_topics_controller.dart';

class EnableTestByTopicsContent extends GetView<EnableTestByTopicsController> {
  const EnableTestByTopicsContent({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: _buildTestsList(),
    );
  }

  Widget _buildTestsList() {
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
          AppText(
            'Tests List',
            style: AppTextStyle.titleLarge,
            fontWeight: FontWeight.w600,
          ),
          const SizedBox(height: 12),
          ...controller.tests.map((test) {
            return _buildTestCard(test);
          }).toList(),
        ],
      );
    });
  }

  Widget _buildTestCard(TestModel test) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: test.enabled ? AppColors.primary : AppColors.border,
          width: test.enabled ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: test.enabled
                  ? AppColors.primary.withOpacity(0.1)
                  : AppColors.border.withOpacity(0.5),
              shape: BoxShape.circle,
            ),
            child: Icon(
              test.enabled ? Icons.check_circle : Icons.circle_outlined,
              color: test.enabled ? AppColors.primary : AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  test.testName,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
                if (test.testCode.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  AppText(
                    'Code: ${test.testCode}',
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ],
                if (test.description != null &&
                    test.description!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  AppText(
                    test.description!,
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: test.enabled
                  ? AppColors.success.withOpacity(0.1)
                  : AppColors.textSecondary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: AppText(
              test.enabled ? 'Enabled' : 'Disabled',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: test.enabled ? AppColors.success : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
