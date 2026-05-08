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

    final sortedKeys = grouped.keys.toList()..sort();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      children: sortedKeys.map((phase) {
        final items = grouped[phase]!;
        final completed = items.where((e) => e.isCompleted).length;
        final allotment = controller.allotmentMap[phase];

        return _phaseAccordion(
          context: context,
          phase: phase,
          items: items,
          completedCount: completed,
          allotment: allotment,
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
    PhaseAllotment? allotment,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          childrenPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _phaseBadge(phase),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Phase $phase',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  Text(
                    '$completedCount / ${items.length} topics',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              if (allotment != null) ...[
                const SizedBox(height: 8),
                _hoursRow(allotment),
              ],
            ],
          ),
          children: items.map((item) {
            final topicAllotment = allotment?.topics[item.chapter];
            return _phaseItemRow(item, topicAllotment);
          }).toList(),
        ),
      ),
    );
  }

  Widget _hoursRow(PhaseAllotment a) {
    return Row(
      children: [
        _hourChip(label: 'Est', hours: a.estHours,
            fg: const Color(0xFF374151)),
        const SizedBox(width: 8),
        _hourChip(label: 'Done', hours: a.allottedHours,
            fg: const Color(0xFF15803D)),
        const SizedBox(width: 8),
        _hourChip(label: 'Left', hours: a.remainingHours,
            fg: a.remainingHours > 0
                ? const Color(0xFFDC2626)
                : AppColors.textSecondary),
      ],
    );
  }

  Widget _topicHourText(String text, Color color) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: color,
      ),
    );
  }

  Widget _hourChip({
    required String label,
    required int hours,
    required Color fg,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$label: ${hours}h',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: fg,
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
  Widget _phaseItemRow(PhasePlanItem item, TopicAllotment? topicAllotment) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(width: 32),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.chapter,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                if (topicAllotment != null)
                  Row(
                    children: [
                      _topicHourText('Est: ${topicAllotment.estHours}h',
                          const Color(0xFF374151)),
                      const Text('  •  ',
                          style: TextStyle(
                              fontSize: 11, color: AppColors.textSecondary)),
                      _topicHourText('Done: ${topicAllotment.allottedHours}h',
                          const Color(0xFF15803D)),
                      const Text('  •  ',
                          style: TextStyle(
                              fontSize: 11, color: AppColors.textSecondary)),
                      _topicHourText(
                        'Left: ${topicAllotment.remainingHours}h',
                        topicAllotment.remainingHours > 0
                            ? const Color(0xFFDC2626)
                            : AppColors.textSecondary,
                      ),
                    ],
                  )
                else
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
