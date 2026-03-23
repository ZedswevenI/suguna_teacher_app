class LibraryMaterialModel {
  final String id;
  final String materialId;
  final String title;
  final String description;
  final List<AttachmentModel> attachments;
  final int classNo;
  final String subjectId;
  final String subjectName;
  final String subjectCode;
  final List<String> batchIds;
  final List<String> studentIds;
  final String topicId;
  final int availableFrom;
  final int availableUntil;
  final String status;
  final String createdAt;

  LibraryMaterialModel({
    required this.id,
    required this.materialId,
    required this.title,
    required this.description,
    required this.attachments,
    required this.classNo,
    required this.subjectId,
    required this.subjectName,
    required this.subjectCode,
    required this.batchIds,
    required this.studentIds,
    this.topicId = '',
    required this.availableFrom,
    required this.availableUntil,
    required this.status,
    required this.createdAt,
  });

  factory LibraryMaterialModel.fromJson(Map<String, dynamic> json) {
    final subjectRaw = json['subjectId'];
    String subjectId = '';
    String subjectName = '';
    String subjectCode = '';
    if (subjectRaw is Map<String, dynamic>) {
      subjectId = subjectRaw['_id'] ?? '';
      subjectName = subjectRaw['subjectName'] ?? '';
      subjectCode = subjectRaw['subjectCode'] ?? '';
    } else if (subjectRaw is String) {
      subjectId = subjectRaw;
    }

    final attachmentsRaw = json['attachmentUrl'] as List<dynamic>? ?? [];
    final attachments = attachmentsRaw
        .map((a) => AttachmentModel.fromJson(a as Map<String, dynamic>))
        .toList();

    return LibraryMaterialModel(
      id: json['_id'] ?? '',
      materialId: json['materialId'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      attachments: attachments,
      classNo: json['classNo'] ?? 0,
      subjectId: subjectId,
      subjectName: subjectName,
      subjectCode: subjectCode,
      batchIds: List<String>.from(json['batchIds'] ?? []),
      studentIds: List<String>.from(json['studentIds'] ?? []),
      topicId: json['topicId'] ?? '',
      availableFrom: json['availableFrom'] ?? 0,
      availableUntil: json['availableUntil'] ?? 0,
      status: json['status'] ?? '',
      createdAt: json['createdAt'] ?? '',
    );
  }
}

class AttachmentModel {
  final String url;
  final String id;

  AttachmentModel({required this.url, required this.id});

  factory AttachmentModel.fromJson(Map<String, dynamic> json) {
    return AttachmentModel(
      url: json['url'] ?? '',
      id: json['_id'] ?? '',
    );
  }
}
