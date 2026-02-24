import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/theme/app_colors.dart';
import 'package:suguna_teachers_app/core/utils/responsive_helper.dart';
import 'package:suguna_teachers_app/core/widgets/app_text.dart';
import 'package:suguna_teachers_app/modules/assignment_control/controllers/assignment_control_controller.dart';

import '../../../core/models/assignment_models.dart';

class AssignmentControlContent extends GetView<AssignmentControlController> {
  const AssignmentControlContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: Column(
        children: [
          _buildHeader(context),
          // Expanded(child: _buildTopicsList()),
        ],
      ),
    );
  }

  // ---------------- HEADER ----------------
  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: ResponsiveHelper.isTablet(context)
          ? ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: _headerContent(),
            )
          : _headerContent(),
    );
  }

  Widget _headerContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Obx(
              () => Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.backgroundLight,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: controller.isLoadingSubjects.value
                ? const Center(
              child: SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
                :DropdownButtonHideUnderline(
              child: Obx(() => DropdownButton<String>(
                value: controller.selectedClass.value,
                isExpanded: true,
                hint: const AppText('Select Class'),
                items: controller.classes.map((classNo) {
                  return DropdownMenuItem<String>(
                    value: classNo,
                    child: AppText(
                      classNo,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  );
                }).toList(),
                onChanged: (String? value) {
                  controller.onClassSelected(value);
                },
              )),
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Subject Dropdown
        Obx(
          () => Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.backgroundLight,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: controller.isLoadingSubjects.value
                ? const Center(
                    child: SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : DropdownButtonHideUnderline(
                    child: DropdownButton<SubjectModel>(
                      value: controller.selectedSubject.value,
                      isExpanded: true,
                      hint: const AppText('Select Subject'),
                      items: controller.subjects.map((SubjectModel subject) {
                        return DropdownMenuItem<SubjectModel>(
                          value: subject,
                          child: AppText(
                            subject.subjectName,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        );
                      }).toList(),
                      onChanged: (SubjectModel? value) {
                        controller.onSubjectSelected(value);
                      },
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 12),
        // Batch Dropdown
        Obx(
          () => Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.backgroundLight,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: controller.isLoadingBatches.value
                ? const Center(
                    child: SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : DropdownButtonHideUnderline(
                    child: DropdownButton<BatchModel>(
                      value: controller.selectedBatch.value,
                      isExpanded: true,
                      hint: const AppText('Select Batch'),
                      items: controller.filteredBatch.map((BatchModel batch) {
                        return DropdownMenuItem<BatchModel>(
                          value: batch,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AppText(
                                batch.batchCode,
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                              AppText(
                                'Class ${batch.classNo} • ${batch.centerName}',
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (BatchModel? value) {
                        controller.onBatchSelected(value);
                      },
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 16),
        // Submit Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: controller.submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.textWhite,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 2,
            ),
            child: const AppText(
              'Submit',
              style: AppTextStyle.titleMedium,
              color: AppColors.textWhite,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // ---------------- TOPICS LIST ----------------
  Widget _buildTopicsList() {
    return Obx(() {
      if (controller.selectedSubject.value == null ||
          controller.selectedBatch.value == null) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(32.0),
            child: AppText(
              'Please select subject and batch',
              color: AppColors.textSecondary,
            ),
          ),
        );
      }

      if (controller.isLoadingTopics.value) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(32.0),
            child: CircularProgressIndicator(),
          ),
        );
      }

      if (controller.topics.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: AppText('No topics found', color: AppColors.textSecondary),
          ),
        );
      }

      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        children: [
          AppText(
            'Topics List',
            style: AppTextStyle.titleLarge,
            fontWeight: FontWeight.w600,
          ),
          const SizedBox(height: 12),
          ...controller.topics.map((topic) {
            return _buildTopicCard(topic);
          }).toList(),
        ],
      );
    });
  }

  Widget _buildTopicCard(TopicModel topic) {
    return GestureDetector(
      onTap: () {
        controller.navigateToEnableTestByTopics(topic);
      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: topic.enabled ? AppColors.primary : AppColors.border,
            width: topic.enabled ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: topic.enabled
                    ? AppColors.primary.withOpacity(0.1)
                    : AppColors.border.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              child: Icon(
                topic.enabled ? Icons.check_circle : Icons.circle_outlined,
                color: topic.enabled
                    ? AppColors.primary
                    : AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    topic.topicName,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      AppText(
                        'Code: ${topic.topicCode} • Tests: ${topic.enabledTestCount}',
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                      // if (controller.topicHasTests(topic.topicId)) ...[
                      //   const SizedBox(width: 8),
                      //   Container(
                      //     padding: const EdgeInsets.symmetric(
                      //       horizontal: 6,
                      //       vertical: 2,
                      //     ),
                      //     decoration: BoxDecoration(
                      //       color: AppColors.primary.withOpacity(0.1),
                      //       borderRadius: BorderRadius.circular(4),
                      //     ),
                      //     child: AppText(
                      //       'Has Tests',
                      //       fontSize: 10,
                      //       fontWeight: FontWeight.w600,
                      //       color: AppColors.primary,
                      //     ),
                      //   ),
                      // ],
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: topic.enabled
                    ? AppColors.success.withOpacity(0.1)
                    : AppColors.textSecondary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: AppText(
                topic.enabled ? 'Enabled' : 'Disabled',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: topic.enabled
                    ? AppColors.success
                    : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
