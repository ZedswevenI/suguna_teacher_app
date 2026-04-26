class PerformanceSummaryModel {
  bool? status;
  List<StudentPerformanceData>? data;

  PerformanceSummaryModel({this.status, this.data});

  PerformanceSummaryModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['data'] != null) {
      data = <StudentPerformanceData>[];
      json['data'].forEach((v) {
        data!.add(StudentPerformanceData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class StudentPerformanceData {
  String? studentId;
  String? admissionNo;
  String? studentName;
  PerformanceSummary? summary;

  StudentPerformanceData(
      {this.studentId, this.admissionNo, this.studentName, this.summary});

  StudentPerformanceData.fromJson(Map<String, dynamic> json) {
    studentId = json['studentId'];
    admissionNo = json['admissionNo'];
    studentName = json['studentName'];
    summary =
        json['summary'] != null ? PerformanceSummary.fromJson(json['summary']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['studentId'] = studentId;
    data['admissionNo'] = admissionNo;
    data['studentName'] = studentName;
    if (summary != null) {
      data['summary'] = summary!.toJson();
    }
    return data;
  }
}

class PerformanceSummary {
  dynamic assignmentAvgCgpa;
  dynamic assignmentAvgPct;
  int? assignmentSubjectCount;
  dynamic mockAvgPct;
  dynamic mockBestPct;
  int? mockBestRank;
  int? mockExamCount;
  dynamic schoolAvgPct;
  dynamic schoolBestPct;
  int? schoolExamCount;
  dynamic combinedScore;
  int? batchRank;
  int? lastSyncedAt;

  PerformanceSummary(
      {this.assignmentAvgCgpa,
      this.assignmentAvgPct,
      this.assignmentSubjectCount,
      this.mockAvgPct,
      this.mockBestPct,
      this.mockBestRank,
      this.mockExamCount,
      this.schoolAvgPct,
      this.schoolBestPct,
      this.schoolExamCount,
      this.combinedScore,
      this.batchRank,
      this.lastSyncedAt});

  PerformanceSummary.fromJson(Map<String, dynamic> json) {
    assignmentAvgCgpa = json['assignmentAvgCgpa'];
    assignmentAvgPct = json['assignmentAvgPct'];
    assignmentSubjectCount = json['assignmentSubjectCount'];
    mockAvgPct = json['mockAvgPct'];
    mockBestPct = json['mockBestPct'];
    mockBestRank = json['mockBestRank'];
    mockExamCount = json['mockExamCount'];
    schoolAvgPct = json['schoolAvgPct'];
    schoolBestPct = json['schoolBestPct'];
    schoolExamCount = json['schoolExamCount'];
    combinedScore = json['combinedScore'];
    batchRank = json['batchRank'];
    lastSyncedAt = json['lastSyncedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['assignmentAvgCgpa'] = assignmentAvgCgpa;
    data['assignmentAvgPct'] = assignmentAvgPct;
    data['assignmentSubjectCount'] = assignmentSubjectCount;
    data['mockAvgPct'] = mockAvgPct;
    data['mockBestPct'] = mockBestPct;
    data['mockBestRank'] = mockBestRank;
    data['mockExamCount'] = mockExamCount;
    data['schoolAvgPct'] = schoolAvgPct;
    data['schoolBestPct'] = schoolBestPct;
    data['schoolExamCount'] = schoolExamCount;
    data['combinedScore'] = combinedScore;
    data['batchRank'] = batchRank;
    data['lastSyncedAt'] = lastSyncedAt;
    return data;
  }
}
