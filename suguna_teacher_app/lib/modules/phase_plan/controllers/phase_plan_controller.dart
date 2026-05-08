import 'package:get/get.dart';
import 'package:suguna_teachers_app/core/services/phase_service.dart';

import '../../../core/services/auth_service.dart';
import '../../batch_control/controllers/batch_control_controller.dart';

class PhasePlanItem {
  final int phase;
  final int seq;
  final String chapter;
  final String courseCode;
  final int hours;
  final bool isCompleted;

  PhasePlanItem({
    required this.phase,
    required this.seq,
    required this.chapter,
    required this.courseCode,
    required this.hours,
    this.isCompleted = false,
  });
}

class TopicAllotment {
  final String topicName;
  final int estHours;
  final int allottedHours;
  final int remainingHours;

  TopicAllotment({
    required this.topicName,
    required this.estHours,
    required this.allottedHours,
    required this.remainingHours,
  });

  factory TopicAllotment.fromJson(Map<String, dynamic> json) {
    int toInt(dynamic v) =>
        (v is int) ? v : int.tryParse('${v ?? 0}') ?? 0;
    return TopicAllotment(
      topicName: (json['topicName'] ?? '').toString(),
      estHours: toInt(json['estHours']),
      allottedHours: toInt(json['allottedHours']),
      remainingHours: toInt(json['remainingHours']),
    );
  }
}

class PhaseAllotment {
  final String phaseName;
  final int estHours;
  final int allottedHours;
  final int remainingHours;
  // keyed by topicName for O(1) lookup
  final Map<String, TopicAllotment> topics;

  PhaseAllotment({
    required this.phaseName,
    required this.estHours,
    required this.allottedHours,
    required this.remainingHours,
    this.topics = const {},
  });

  factory PhaseAllotment.fromJson(Map<String, dynamic> json) {
    int toInt(dynamic v) =>
        (v is int) ? v : int.tryParse('${v ?? 0}') ?? 0;

    final topicList = (json['topics'] as List<dynamic>?) ?? [];
    final topicMap = <String, TopicAllotment>{};
    for (final t in topicList) {
      final ta = TopicAllotment.fromJson(t as Map<String, dynamic>);
      topicMap[ta.topicName] = ta;
    }

    return PhaseAllotment(
      phaseName: (json['phaseName'] ?? '').toString(),
      estHours: toInt(json['estHours']),
      allottedHours: toInt(json['allottedHours']),
      remainingHours: toInt(json['remainingHours']),
      topics: topicMap,
    );
  }
}

class PhasePlanController extends GetxController {
  var isLoading = false.obs;

  PhaseService phaseService = PhaseService();

  final AuthService _authService = AuthService();


  // Faculty and Batch Information
  var batchCode = BatchControlController.to.selectedBatch.value?.batchName.obs;
  var subject =  BatchControlController.to.selectedSubject.value?.subjectName.obs;
  var className =  BatchControlController.to.selectedClass.value.obs;
  // var programCode = '9020'.obs;


  // Phase Plan Items
  var phasePlanItems = <PhasePlanItem>[].obs;

  // Allotment data keyed by extracted phase number (e.g. "1" or "Phase 1" → 1)
  var allotmentMap = <int, PhaseAllotment>{}.obs;

  @override
  void onInit() {
    super.onInit();
    loadPhasePlan();
  }


  @override
  void onReady() {
    super.onInit();
    // loadPhasePlan();
  }

  String? get tenantId {
    final userData = _authService.getUserData();
    return userData?['tenantId'] as String?;
  }

  Future<void> loadPhasePlan() async {
    try {
      isLoading.value = true;
      final batch = BatchControlController.to.selectedBatch.value;
      final classNo = int.tryParse(
          BatchControlController.to.selectedClass.value ?? '0') ??
          0;
      final subjectId =
          BatchControlController.to.selectedSubject.value?.id ?? '';

      final results = await Future.wait([
        phaseService.getPhasePLan(
          entiId: tenantId ?? '',
          batchId: batch?.id ?? '',
          programId: batch?.programId ?? '',
          classNo: classNo,
          subjectId: subjectId,
        ),
        phaseService.getPhaseAllotmentReport(
          entiId: tenantId ?? '',
          batchCode: batch?.batchCode ?? '',
          subjectId: subjectId,
          classNo: classNo,
        ),
      ]);

      final phasePlanRes = results[0];
      final allotmentRes = results[1];

      if (phasePlanRes['status'] == true && phasePlanRes['data'] != null) {
        loadPhasePlanFromApi(phasePlanRes);
      }

      if (allotmentRes['status'] == true) {
        _loadAllotmentFromApi(allotmentRes);
      }

      // // Sample data
      // phasePlanItems.value = [
      //   // Phase 1
      //   PhasePlanItem(
      //     phase: 1,
      //     seq: 1,
      //     chapter: 'NIS',
      //     courseCode: 'M0901',
      //     hours: 6,
      //     isCompleted: true,
      //   ),
      //   PhasePlanItem(
      //     phase: 1,
      //     seq: 2,
      //     chapter: 'Polynomials',
      //     courseCode: 'M0902',
      //     hours: 10,
      //     isCompleted: true,
      //   ),
      //   PhasePlanItem(
      //     phase: 1,
      //     seq: 3,
      //     chapter: 'Euclid Geometry',
      //     courseCode: 'M0903',
      //     hours: 5,
      //     isCompleted: true,
      //   ),
      //   PhasePlanItem(
      //     phase: 1,
      //     seq: 4,
      //     chapter: 'Lines and Angles',
      //     courseCode: 'M0904',
      //     hours: 8,
      //     isCompleted: true,
      //   ),
      //   // Phase 2
      //   PhasePlanItem(
      //     phase: 2,
      //     seq: 1,
      //     chapter: 'Triangles',
      //     courseCode: 'M0906',
      //     hours: 6,
      //     isCompleted: true,
      //   ),
      //   PhasePlanItem(
      //     phase: 2,
      //     seq: 2,
      //     chapter: 'Co-ordinate Geometry-1',
      //     courseCode: 'M0914',
      //     hours: 4,
      //     isCompleted: true,
      //   ),
      //   PhasePlanItem(
      //     phase: 2,
      //     seq: 3,
      //     chapter: 'Herons Formula',
      //     courseCode: 'M0911',
      //     hours: 4,
      //     isCompleted: true,
      //   ),
      //   PhasePlanItem(
      //     phase: 2,
      //     seq: 4,
      //     chapter: 'LETV-1',
      //     courseCode: 'M0905',
      //     hours: 5,
      //     isCompleted: true,
      //   ),
      //   // Phase 3
      //   PhasePlanItem(
      //     phase: 3,
      //     seq: 1,
      //     chapter: 'Quadrilateral',
      //     courseCode: 'M0907',
      //     hours: 8,
      //     isCompleted: true,
      //   ),
      //   PhasePlanItem(
      //     phase: 3,
      //     seq: 2,
      //     chapter: 'Areas of Parallelograms',
      //     courseCode: 'M0908',
      //     hours: 6,
      //     isCompleted: false,
      //   ),
      //   PhasePlanItem(
      //     phase: 3,
      //     seq: 3,
      //     chapter: 'Circles',
      //     courseCode: 'M0909',
      //     hours: 10,
      //     isCompleted: false,
      //   ),
      // ];

      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      Get.snackbar(
        'Error',
        'Failed to load phase plan: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void _loadAllotmentFromApi(Map<String, dynamic> res) {
    final phases =
        ((res['data'] as Map<String, dynamic>?)?['phases'] as List<dynamic>?) ??
            [];
    final map = <int, PhaseAllotment>{};
    for (var i = 0; i < phases.length; i++) {
      final a = PhaseAllotment.fromJson(phases[i] as Map<String, dynamic>);
      // phaseName may be "1", "Phase 1", "Phase-2" — extract trailing number
      final trailing = RegExp(r'(\d+)\s*$').firstMatch(a.phaseName)?.group(1);
      final key = int.tryParse(trailing ?? '') ?? (i + 1);
      map[key] = a;
    }
    allotmentMap.value = map;
  }


  void loadPhasePlanFromApi(Map<String, dynamic> apiResponse) {
    final List<dynamic> data = apiResponse['data'] ?? [];
    final List<PhasePlanItem> items = [];

    for (var i = 0; i < data.length; i++) {
      final phaseData = data[i] as Map<String, dynamic>;
      final phaseName = '${phaseData['phaseName'] ?? ''}';
      final trailingDigits =
      RegExp(r'(\d+)\s*$').firstMatch(phaseName)?.group(1);
      final int phase = int.tryParse(trailingDigits ?? '') ??
          (phaseData['sortOrder'] is int
              ? phaseData['sortOrder'] as int
              : i + 1);
      final List<dynamic> topics = phaseData['topics'] ?? [];

      for (final topic in topics) {
        items.add(
          PhasePlanItem(
            phase: phase,
            seq: topic['sortOrder'] ?? 1,
            chapter: topic['topicName'] ?? '',
            courseCode: topic['topicId'] ?? '',
            hours: topic['estHours'] ?? 0,
            isCompleted: false, // update if API returns progress
          ),
        );
      }
    }

    phasePlanItems.value = items;
  }

  void toggleCompletion(PhasePlanItem item) {
    final index = phasePlanItems.indexWhere(
          (i) =>
      i.phase == item.phase &&
          i.seq == item.seq &&
          i.chapter == item.chapter,
    );
    if (index != -1) {
      phasePlanItems[index] = PhasePlanItem(
        phase: item.phase,
        seq: item.seq,
        chapter: item.chapter,
        courseCode: item.courseCode,
        hours: item.hours,
        isCompleted: !item.isCompleted,
      );
      phasePlanItems.refresh();
      // TODO: Update completion status via API
    }
  }
//
// void refreshPhasePlan() {
//   loadPhasePlan();
// }
}
