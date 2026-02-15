import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/theme/app_colors.dart';
import 'package:suguna_teachers_app/core/widgets/app_text.dart';
import 'package:suguna_teachers_app/modules/topics_list/controllers/topics_list_controller.dart';

class TopicsListContent extends GetView {
  const TopicsListContent({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder(
      id: "topics",
      init: TopicsListController(),
      builder:(controller) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // _buildDropdowns(),
              // const SizedBox(height: 24),
              _buildTopicsList(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDropdowns() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Subject Dropdown
        _buildLabel('Select Subject'),
        const SizedBox(height: 8),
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
        const SizedBox(height: 16),

        // Batch Dropdown
        _buildLabel('Select Batch'),
        const SizedBox(height: 8),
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
                      items: controller.batches.map((BatchModel batch) {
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
      ],
    );
  }

  Widget _buildLabel(String text) {
    return AppText(
      text,
      style: AppTextStyle.bodyLarge,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    );
  }

  Widget _buildTopicsList() {
    return Obx(() {
      if (controller.selectedSubject.value == null ||
          controller.selectedBatch.value == null) {
        return const SizedBox.shrink();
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

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLabel('Topics List'),
          const SizedBox(height: 12),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.topics.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final topic = controller.topics[index];
              return _buildTopicCard(topic);
            },
          ),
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
                      if (controller.topicHasTests(topic.topicId)) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: AppText(
                            'Has Tests',
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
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
