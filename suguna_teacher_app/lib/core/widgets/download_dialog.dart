import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:suguna_teachers_app/core/theme/app_colors.dart';
import '../services/library_service.dart';

/// Shows a modal download dialog with a progress spinner and cancel button.
/// Returns the downloaded bytes, or null if cancelled/failed.
Future<Uint8List?> showDownloadDialog({
  required BuildContext context,
  required String fileUrl,
  String? fileName,
}) async {
  final libraryService = LibraryService();
  final cancelToken = CancelToken();
  Uint8List? result;
  bool dismissed = false;

  // Show the dialog
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return WillPopScope(
        onWillPop: () async => false,
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              const CircularProgressIndicator(),
              const SizedBox(height: 20),
              Text(
                'Downloading${fileName != null ? '\n$fileName' : ''}...',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    dismissed = true;
                    cancelToken.cancel('User cancelled download');
                    Navigator.of(dialogContext).pop();
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  // Perform the download
  try {
    result = await libraryService.downloadFileBytes(
      fileUrl: fileUrl,
      cancelToken: cancelToken,
    );
    // Close the dialog if still showing
    if (!dismissed && context.mounted) {
      Navigator.of(context, rootNavigator: true).pop();
    }
  } on DioException catch (e) {
    if (!dismissed && context.mounted) {
      Navigator.of(context, rootNavigator: true).pop();
    }
    if (e.type != DioExceptionType.cancel) {
      rethrow;
    }
    return null;
  } catch (e) {
    if (!dismissed && context.mounted) {
      Navigator.of(context, rootNavigator: true).pop();
    }
    rethrow;
  }

  return dismissed ? null : result;
}
