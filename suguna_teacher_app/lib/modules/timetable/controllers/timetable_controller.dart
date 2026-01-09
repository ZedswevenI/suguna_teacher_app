import 'package:get/get.dart';

class TimetableController extends GetxController {
  RxBool isLoading = false.obs;
  Rx<DateTime> selectedDate = DateTime.now().obs;

  /// Dummy batches (replace with API)
  RxList<BatchModel> batches = <BatchModel>[
    BatchModel(
      batchCode: 'MVLL1',
      timing: '09:00 - 11:00',
      venue: 'Room 203',
      otp: '4567',
      description: 'Physics - Kinematics',
    ),
    BatchModel(
      batchCode: 'MVLL2',
      timing: '12:00 - 02:00',
      venue: 'Room 105',
      otp: 'NA',
      description: 'Chemistry - Atomic Structure',
    ),
    BatchModel(
      batchCode: 'MVLL2',
      timing: '12:00 - 02:00',
      venue: 'Room 105',
      otp: 'NA',
      description: 'Chemistry - Atomic Structure',
    ),
  ].obs;
}

/// ---------------- MODEL ----------------
class BatchModel {
  final String batchCode;
  final String timing;
  final String venue;
  final String otp;
  final String description;

  BatchModel({
    required this.batchCode,
    required this.timing,
    required this.venue,
    required this.otp,
    required this.description,
  });
}

