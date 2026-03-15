import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:suguna_teachers_app/modules/student_profile/controllers/student_profile_controller.dart';

import '../../../core/resources/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive_helper.dart';
import '../../../core/widgets/app_app_bar.dart';
import '../../../core/widgets/app_text.dart';

class StudentProfileView extends GetView<StudentProfileController> {
  const StudentProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadProfileData();
    });
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppAppBar(title: "Student profile"),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return LayoutBuilder(
          builder: (context, constraints) {
            if (ResponsiveHelper.isTablet(context)) {
              return _buildTabletLayout(context);
            } else {
              return _buildMobileLayout(context);
            }
          },
        );
      }),
    );
  }

  // Mobile Layout
  Widget _buildMobileLayout(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Title Section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              children: [
                const SizedBox(height: 16),
                // Student Icon
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.grey[200],
                    border: Border.all(color: AppColors.accentLight, width: 2),
                  ),
                  child: Icon(
                    Icons.school,
                    size: 50,
                    color: Colors.lightBlue[600],
                  ),
                ),
              ],
            ),
          ),
          // Profile Details Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              spacing: 8,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildProfileRow(
                  context,
                  label: AppStrings.name,
                  value: controller.profileData['name'] ?? AppStrings.na,
                  isTablet: false,
                ),
                _buildProfileRow(
                  context,
                  label: AppStrings.enrolmentNo,
                  value: controller.profileData['enrolmentNo'] ?? AppStrings.na,
                  isTablet: false,
                ),
                _buildProfileRow(
                  context,
                  label: AppStrings.programName,
                  value: controller.profileData['programName'] ?? AppStrings.na,
                  isMultiline: true,
                  isTablet: false,
                ),
                _buildProfileRow(
                  context,
                  label: AppStrings.batchCode,
                  value: controller.profileData['batchCode'] ?? AppStrings.na,
                  isTablet: false,
                ),
                _buildProfileRow(
                  context,
                  label: AppStrings.studyCentre,
                  value: controller.profileData['studyCentre'] ?? AppStrings.na,
                  isTablet: false,
                ),
                // _buildProfileRow(
                //   context,
                //   label: "Mission Status",
                //   value: controller.profileData['studyCentre'] ?? AppStrings.na,
                //   isTablet: false,
                // ),
                // _buildProfileRow(
                //   context,
                //   label: "Preparation Mode",
                //   value: controller.profileData['studyCentre'] ?? AppStrings.na,
                //   isTablet: false,
                // ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Tablet/iPad Layout - Centered with larger spacing
  Widget _buildTabletLayout(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Title Section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 48),
                child: Column(
                  children: [
                    // Title
                    AppText(
                      AppStrings.myProfileTitle,
                      style: AppTextStyle.headlineMedium,
                      color: AppColors.accent,
                      fontSize: 36,
                    ),
                    const SizedBox(height: 24),
                    // Student Icon
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.grey[200],
                        border: Border.all(
                          color: AppColors.accentLight,
                          width: 3,
                        ),
                      ),
                      child: Icon(
                        Icons.school,
                        size: 70,
                        color: Colors.lightBlue[600],
                      ),
                    ),
                  ],
                ),
              ),
              // Profile Details Section
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 64,
                  vertical: 32,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildProfileRow(
                      context,
                      label: AppStrings.name,
                      value: controller.profileData['name'] ?? AppStrings.na,
                      isTablet: true,
                    ),
                    const SizedBox(height: 32),
                    _buildProfileRow(
                      context,
                      label: AppStrings.enrolmentNo,
                      value:
                          controller.profileData['enrolmentNo'] ??
                          AppStrings.na,
                      isTablet: true,
                    ),
                    const SizedBox(height: 32),
                    _buildProfileRow(
                      context,
                      label: AppStrings.programName,
                      value:
                          controller.profileData['programName'] ??
                          AppStrings.na,
                      isMultiline: true,
                      isTablet: true,
                    ),
                    const SizedBox(height: 32),
                    // _buildProfileRow(
                    //   context,
                    //   label: AppStrings.batchCode,
                    //   value:
                    //       controller.profileData['batchCode'] ?? AppStrings.na,
                    //   isTablet: true,
                    // ),
                    // const SizedBox(height: 32),
                    // _buildProfileRow(
                    //   context,
                    //   label: AppStrings.studyCentre,
                    //   value:
                    //       controller.profileData['studyCentre'] ??
                    //       AppStrings.na,
                    //   isTablet: true,
                    // ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileRow(
    BuildContext context, {
    required String label,
    required String value,
    bool isMultiline = false,
    required bool isTablet,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          label,
          style: isTablet ? AppTextStyle.titleMedium : AppTextStyle.labelLarge,
          color: AppColors.textSecondary,
          fontSize: isTablet ? 18 : null,
        ),
        SizedBox(height: isTablet ? 12 : 8),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(isTablet ? 18 : 12),
          decoration: BoxDecoration(
            color: AppColors.backgroundLight,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(isTablet ? 12 : 8),
          ),
          child: AppText(
            value,
            style: AppTextStyle.bodyLarge,
            color: AppColors.textPrimary,
            fontSize: isTablet ? 20 : 16,
            maxLines: isMultiline ? null : 1,
            overflow: isMultiline
                ? TextOverflow.visible
                : TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
