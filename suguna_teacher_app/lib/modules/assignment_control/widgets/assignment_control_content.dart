import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/theme/app_colors.dart';
import 'package:suguna_teachers_app/core/utils/responsive_helper.dart';
import 'package:suguna_teachers_app/core/widgets/app_text.dart';
import 'package:suguna_teachers_app/modules/assignment_control/controllers/assignment_control_controller.dart';

class AssignmentControlContent extends GetView<AssignmentControlController> {
  const AssignmentControlContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
          () =>
      controller.isLoading.value
          ? const Center(child: CircularProgressIndicator())
          : Scaffold(
        backgroundColor: AppColors.backgroundLight,
        body: Column(
          children: [
            _buildHeader(context),
            Expanded(child: _buildAccordionList(context)),
          ],
        ),
      ),
    );
  }

  // ---------------- HEADER ----------------
  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.border),
        ),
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
        AppText(
          controller.subject.value,
          fontWeight: FontWeight.w600,
          fontSize: 18,
        ),
        const SizedBox(height: 4),
        AppText(
          '${controller.className.value} • ${controller.batchCode.value}',
          color: AppColors.textSecondary,
        ),
      ],
    );
  }

  // ---------------- ACCORDION LIST ----------------
  Widget _buildAccordionList(BuildContext context) {
    final grouped = <int, List<AssignmentItem>>{};

    for (final item in controller.assignmentItems) {
      grouped.putIfAbsent(item.phase, () => []).add(item);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      children: grouped.entries.map((entry) {
        return _phaseAccordion(
          context: context,
          phase: entry.key,
          items: entry.value,
        );
      }).toList(),
    );
  }

  Widget _phaseAccordion({
    required BuildContext context,
    required int phase,
    required List<AssignmentItem> items,
  }) {
    final completed = items
        .where((e) => e.isCompleted)
        .length;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
        ),
        child: ExpansionTile(
          tilePadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          childrenPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          title: Row(
            children: [
              _phaseBadge(phase),
              const SizedBox(width: 12),
              Expanded(
                child: AppText(
                  'Phase $phase',
                  fontWeight: FontWeight.w600,
                ),
              ),
              AppText(
                '$completed / ${items.length}',
                color: AppColors.textSecondary,
              ),
            ],
          ),
          children: items.map((item) {
            return _assignmentRow(item);
          }).toList(),
        ),
      ),
    );
  }



  Widget _phaseBadge(int phase) {
    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.12),
        shape: BoxShape.circle,
      ),
      child: AppText(
        phase.toString(),
        fontWeight: FontWeight.w600,
        color: AppColors.primary,
      ),
    );
  }

  // ---------------- ASSIGNMENT ROW ----------------
  Widget _assignmentRow(AssignmentItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Checkbox(
            value: item.isCompleted,
            activeColor: AppColors.primary,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            onChanged: (_) => controller.toggleCompletion(item),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  item.chapter,
                  fontWeight: FontWeight.w600,
                ),
                const SizedBox(height: 2),
                AppText(
                  item.topicGroup,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
