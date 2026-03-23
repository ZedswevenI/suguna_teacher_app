import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:suguna_teachers_app/core/routes/app_routes.dart';
import 'package:suguna_teachers_app/core/theme/app_colors.dart';
import 'package:suguna_teachers_app/core/widgets/app_text.dart';
import 'package:suguna_teachers_app/modules/my_library/controllers/my_library_controller.dart';
import '../../../core/models/library_material_model.dart';
import 'package:go_router/go_router.dart';

class LibraryListContent extends StatefulWidget {
  const LibraryListContent({super.key});

  @override
  State<LibraryListContent> createState() => _LibraryListContentState();
}

class _LibraryListContentState extends State<LibraryListContent> {
  final ScrollController _scrollController = ScrollController();
  late MyLibraryController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<MyLibraryController>();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      controller.loadNextPage();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoadingList.value && controller.libraryItems.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.libraryItems.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.library_books_outlined,
                  size: 64, color: AppColors.textSecondary.withOpacity(0.4)),
              const SizedBox(height: 12),
              AppText(
                'No materials uploaded yet',
                style: AppTextStyle.bodyMedium,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: () => controller.fetchLibraryList(refresh: true),
        child: ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          itemCount: controller.libraryItems.length +
              (controller.isLoadingList.value ? 1 : 0),
          itemBuilder: (context, index) {
            if (index >= controller.libraryItems.length) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            return _materialCard(context, controller.libraryItems[index]);
          },
        ),
      );
    });
  }

  Widget _materialCard(BuildContext context, LibraryMaterialModel item) {
    final fromDate = item.availableFrom > 0
        ? DateFormat('dd MMM yyyy')
            .format(DateTime.fromMillisecondsSinceEpoch(item.availableFrom))
        : '—';
    final untilDate = item.availableUntil > 0
        ? DateFormat('dd MMM yyyy')
            .format(DateTime.fromMillisecondsSinceEpoch(item.availableUntil))
        : '—';

    return GestureDetector(
      onTap: () => context.push(AppRoutes.libraryDetail, extra: item),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title row + status badge
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppText(
                    item.title,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(width: 8),
                _statusBadge(item.status),
              ],
            ),
            const SizedBox(height: 6),
            AppText(
              item.description,
              style: AppTextStyle.bodySmall,
              color: AppColors.textSecondary,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            // Subject + class row
            Row(
              children: [
                if (item.subjectName.isNotEmpty) ...[
                  _chip(Icons.book_outlined, item.subjectName),
                  const SizedBox(width: 8),
                ],
                if (item.classNo > 0)
                  _chip(Icons.class_outlined, 'Class ${item.classNo}'),
              ],
            ),
            const SizedBox(height: 8),
            // Date range row
            Row(
              children: [
                const Icon(Icons.calendar_today,
                    size: 13, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                AppText(
                  '$fromDate → $untilDate',
                  style: AppTextStyle.bodySmall,
                  color: AppColors.textSecondary,
                ),
                const Spacer(),
                // Attachment count
                if (item.attachments.isNotEmpty) ...[
                  const Icon(Icons.attach_file,
                      size: 13, color: AppColors.primary),
                  const SizedBox(width: 2),
                  AppText(
                    '${item.attachments.length} file${item.attachments.length > 1 ? 's' : ''}',
                    style: AppTextStyle.bodySmall,
                    color: AppColors.primary,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusBadge(String status) {
    final isActive = status.toLowerCase() == 'active';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: (isActive ? AppColors.success : AppColors.textSecondary)
            .withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: AppText(
        status,
        style: AppTextStyle.bodySmall,
        color: isActive ? AppColors.success : AppColors.textSecondary,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _chip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.primary),
          const SizedBox(width: 4),
          AppText(label,
              style: AppTextStyle.bodySmall, color: AppColors.primary),
        ],
      ),
    );
  }
}
