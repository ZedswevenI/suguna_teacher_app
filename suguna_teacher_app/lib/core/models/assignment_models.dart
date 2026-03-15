

class AssignmentItem {
  final int phase;
  final String chapter;
  final String topicGroup;
  final bool isCompleted;

  AssignmentItem({
    required this.phase,
    required this.chapter,
    required this.topicGroup,
    this.isCompleted = false,
  });
}

class SubjectModel {
  final String id;
  final String subjectCode;
  final String subjectName;
  final String category;

  SubjectModel({
    required this.id,
    required this.subjectCode,
    required this.subjectName,
    required this.category,
  });

  factory SubjectModel.fromJson(Map<String, dynamic> json) {
    return SubjectModel(
      id: json['_id'] ?? '',
      subjectCode: json['subjectCode'] ?? '',
      subjectName: json['subjectName'] ?? '',
      category: json['category'] ?? '',
    );
  }
}

class BatchModel {
  final String id;
  final String batchName;
  final String batchCode;
  final int classNo;
  final String programName;
  final String programId;

  final String batchId;
  final String centerName;
  List<StaffMap>? staffMap;

  BatchModel({
    required this.id,
    required this.batchName,
    required this.batchCode,
    required this.programId,
    required this.classNo,
    required this.batchId,
    required this.staffMap,
    required this.programName,
    required this.centerName,
  });

  factory BatchModel.fromJson(Map<String, dynamic> json) {
    return BatchModel(
      id: json['batchId'] ?? json['batchId'] ?? '',
      batchName: json['batchName'] ?? '',
      batchCode: json['batchCode'] ?? '',
      programId: json['programId'] ?? '',
      classNo: json['classNo'] ?? 0,
      batchId: json['batchId'] ?? '',
      staffMap: json['staffMap'] != null
          ? (json['staffMap'] as List).map((e) => StaffMap.fromJson(e)).toList()
          : [],
      programName: json['programName'] ?? '',
      centerName: json['centerName'] ?? '',
    );
  }
}

class StaffMap {
  String? subjectId;
  String? subjectName;
  String? staffId;
  String? staffName;

  StaffMap({this.subjectId, this.subjectName, this.staffId, this.staffName});

  StaffMap.fromJson(Map<String, dynamic> json) {
    subjectId = json['subjectId'];
    subjectName = json['subjectName'];
    staffId = json['staffId'];
    staffName = json['staffName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['subjectId'] = subjectId;
    data['subjectName'] = subjectName;
    data['staffId'] = staffId;
    data['staffName'] = staffName;
    return data;
  }
}

class TopicModel {
  final String topicId;
  final String topicName;
  final String topicCode;
  final bool enabled;
  final int enabledTestCount;

  TopicModel({
    required this.topicId,
    required this.topicName,
    required this.topicCode,
    required this.enabled,
    required this.enabledTestCount,
  });

  factory TopicModel.fromJson(Map<String, dynamic> json) {
    return TopicModel(
      topicId: json['topicId'] ?? '',
      topicName: json['topicName'] ?? '',
      topicCode: json['topicCode'] ?? '',
      enabled: json['enabled'] ?? false,
      enabledTestCount: json['enabledTestCount'] ?? 0,
    );
  }
}
