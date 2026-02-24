import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/theme/app_colors.dart';
import 'package:suguna_teachers_app/core/utils/responsive_helper.dart';
import 'package:suguna_teachers_app/modules/phase_plan/controllers/phase_plan_controller.dart';

class PhasePlanContent extends GetView<PhasePlanController> {
  const PhasePlanContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
          () => controller.isLoading.value
          ? const Center(child: CircularProgressIndicator())
          : Scaffold(
        backgroundColor: AppColors.backgroundLight,
        body: Column(
          children: [
            _buildHeader(context),
            if (controller.phasePlanItems!.value.isEmpty) Center(child:  Padding(
              padding: EdgeInsets.only(top: 300),
              child: Text(
                "No phase added yet",
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textPrimary,
                  letterSpacing: 0.4,
                ),
              ),
            ),) else Expanded(child: _buildAccordionList(context)),
          ],
        ),
      ),
    );
  }

  // ---------------- HEADER (INFO CARD) ----------------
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
        child: _headerContent(context),
      )
          : _headerContent(context),
    );
  }

  Widget _headerContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Main Title
        Text(
          controller.subject?.value.toUpperCase() ?? '',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 6),

        // Meta Info
        Text(
          '${controller.className.value} • '
              'Batch ${controller.batchCode?.value} ',
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),

        // const SizedBox(height: 12),
        // Faculty Badge
        // _facultyBadge(controller.facultyName.value),
      ],
    );
  }

  Widget _facultyBadge(String facultyName) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.person_outline,
            size: 18,
            color: AppColors.primary,
          ),
          const SizedBox(width: 8),
          Text(
            facultyName,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }



  // ---------------- ACCORDION LIST ----------------
  Widget _buildAccordionList(BuildContext context) {
    final grouped = <int, List<PhasePlanItem>>{};

    for (final item in controller.phasePlanItems) {
      grouped.putIfAbsent(item.phase, () => []).add(item);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      children: grouped.entries.map((entry) {
        final completed =
            entry.value.where((e) => e.isCompleted).length;

        return _phaseAccordion(
          context: context,
          phase: entry.key,
          items: entry.value,
          completedCount: completed,
        );
      }).toList(),
    );
  }

  // ---------------- PHASE ACCORDION ----------------
  Widget _phaseAccordion({
    required BuildContext context,
    required int phase,
    required List<PhasePlanItem> items,
    required int completedCount,
  }) {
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
                child: Text(
                  'Phase $phase',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '$completedCount / ${items.length}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          children: items.map((item) {
            return _phaseItemRow(item);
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
      child: Text(
        phase.toString(),
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: AppColors.primary,
        ),
      ),
    );
  }

  // ---------------- PHASE ITEM ROW ----------------
  Widget _phaseItemRow(PhasePlanItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Checkbox(
          //   value: item.isCompleted,
          //   activeColor: AppColors.primary,
          //   materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          //   onChanged: (_) => controller.toggleCompletion(item),
          // ),
          const SizedBox(width: 32),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.chapter,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Seq ${item.seq} • ${item.hours} hrs',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
