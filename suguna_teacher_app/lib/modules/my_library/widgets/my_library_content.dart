import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/theme/app_colors.dart';
import 'package:suguna_teachers_app/core/utils/responsive_helper.dart';
import 'package:suguna_teachers_app/core/widgets/app_text.dart';
import 'package:suguna_teachers_app/modules/my_library/controllers/my_library_controller.dart';

class MyLibraryContent extends GetView<MyLibraryController> {
  const MyLibraryContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
          () => controller.isLoading.value
          ? const Center(child: CircularProgressIndicator())
          : Scaffold(
        backgroundColor: AppColors.backgroundLight,
        body: SingleChildScrollView(
          padding: ResponsiveHelper.getHorizontalPadding(context)
              .copyWith(top: 20, bottom: 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: _buildForm(context),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------- FORM ----------------
  Widget _buildForm(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeaderCard(),
        const SizedBox(height: 24),
        _buildSectionCard(
          title: 'Material Details',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _label('Title'),
              _textField(
                controller: controller.titleController,
                hint: 'Maximum 160 characters',
                maxLength: 160,
                onChanged: controller.updateTitle,
              ),
              const SizedBox(height: 20),
              _label('Description'),
              _textField(
                controller: controller.descriptionController,
                hint: 'Maximum 500 characters',
                maxLength: 500,
                maxLines: 4,
                onChanged: controller.updateDescription,
              ),
              const SizedBox(height: 20),
              _label('PDF File'),
              _filePickerField(context),
            ],
          ),
        ),
        const SizedBox(height: 28),
        _uploadButton(),
      ],
    );
  }

  // ---------------- HEADER ----------------
  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          _headerItem('Faculty', controller.facultyName.value),
          const SizedBox(width: 12),
          _headerItem('Subject', controller.subject.value, alignEnd: true),
        ],
      ),
    );
  }

  Widget _headerItem(String label, String value, {bool alignEnd = false}) {
    return Expanded(
      child: Column(
        crossAxisAlignment:
        alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          AppText(
            label.toUpperCase(),
            style: AppTextStyle.bodySmall,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 4),
          AppText(
            value,
            style: AppTextStyle.bodyMedium,
            fontWeight: FontWeight.w600,
          ),
        ],
      ),
    );
  }

  // ---------------- SECTION CARD ----------------
  Widget _buildSectionCard({
    required String title,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            title,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  // ---------------- INPUTS ----------------
  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: AppText(
        text,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String hint,
    required int maxLength,
    required void Function(String) onChanged,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      maxLength: maxLength,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: AppColors.backgroundLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        counterText: '',
      ),
    );
  }

  // ---------------- FILE PICKER ----------------
  Widget _filePickerField(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller.fileNameController,
            onChanged: controller.updateFileName,
            decoration: InputDecoration(
              hintText: 'PDF file name (without .pdf)',
              filled: true,
              fillColor: AppColors.backgroundLight,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
              contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),
        ),
        const SizedBox(width: 12),
        InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            // AlertDialog(
            //   title: const AppText('Select PDF File'),
            //   content: const AppText(
            //     'File picker will be implemented later.',
            //   ),
            //   actions: [
            //     TextButton(
            //       onPressed: Get.back,
            //       child: const AppText('OK'),
            //     ),
            //   ],
            // )
          },
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.attach_file,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }

  // ---------------- UPLOAD BUTTON ----------------
  Widget _uploadButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed:
        controller.isLoading.value ? null : controller.uploadReadingMaterial,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Obx(
              () => controller.isLoading.value
              ? const SizedBox(
            height: 22,
            width: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor:
              AlwaysStoppedAnimation(AppColors.textWhite),
            ),
          )
              : const AppText(
            'Upload Material',
            fontWeight: FontWeight.w600,
            color: AppColors.textWhite,
          ),
        ),
      ),
    );
  }
}
