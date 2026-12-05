import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:suguna_teachers_app/core/models/performance_summary_model.dart';
import 'package:suguna_teachers_app/core/services/auth_service.dart';
import 'package:suguna_teachers_app/core/services/performance_service.dart';
import 'package:suguna_teachers_app/core/widgets/app_app_bar.dart';
import 'package:suguna_teachers_app/modules/student_performance_report/views/student_exam_result_view.dart';
import 'package:suguna_teachers_app/modules/student_performance_report/widgets/student_summary_detail_sheet.dart';

class StudentExamListView extends StatefulWidget {
  final String studentId;
  final String admissionNo;
  final String studentName;
  final String batchCode;
  final String? selectedSubjectId;
  final String? selectedSubjectName;
  final PerformanceSummary? summary;

  const StudentExamListView({
    super.key,
    required this.studentId,
    required this.admissionNo,
    required this.studentName,
    required this.batchCode,
    this.selectedSubjectId,
    this.selectedSubjectName,
    this.summary,
  });

  @override
  State<StudentExamListView> createState() => _StudentExamListViewState();
}

class _StudentExamListViewState extends State<StudentExamListView> {
  final PerformanceService _performanceService = PerformanceService();
  final AuthService _authService = AuthService();

  bool _isLoading = true;
  String? _error;
  List<Map<String, dynamic>> _mockExams = [];
  List<Map<String, dynamic>> _schoolExams = [];
  int _tabIndex = 0; // 0 = Mock Exams, 1 = School Exams

  String get _tenantId =>
      (_authService.getUserData()?['tenantId'] ?? '').toString();

  @override
  void initState() {
    super.initState();
    _loadExams();
  }

  Future<void> _loadExams() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _performanceService.getStudentMockList(
          entiId: _tenantId,
          studentId: widget.studentId,
        ),
        _performanceService.getStudentSchoolList(
          entiId: _tenantId,
          studentId: widget.studentId,
        ),
      ]);

      final mockRes = results[0];
      final schoolRes = results[1];

      setState(() {
        _mockExams = List<Map<String, dynamic>>.from(mockRes['data'] ?? []);
        _schoolExams = List<Map<String, dynamic>>.from(schoolRes['data'] ?? []);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load exams: $e';
        _isLoading = false;
      });
    }
  }

  String _formatDate(dynamic ts) {
    if (ts == null) return '--';
    final ms = ts is num ? ts.toInt() : int.tryParse(ts.toString());
    if (ms == null) return '--';
    return DateFormat('dd MMM yyyy').format(
      DateTime.fromMillisecondsSinceEpoch(ms),
    );
  }

  void _openSummarySheet() {
    if (widget.summary == null) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StudentSummaryDetailSheet(
        studentData: StudentPerformanceData(
          studentId: widget.studentId,
          admissionNo: widget.admissionNo,
          studentName: widget.studentName,
          summary: widget.summary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: const AppAppBar(title: 'Student Exams'),
      body: Column(
        children: [
          _buildStudentHeader(),
          _buildTabBar(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(_error!, textAlign: TextAlign.center),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: _loadExams,
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : _tabIndex == 0
                        ? _buildMockExamList()
                        : _buildSchoolExamList(),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentHeader() {
    final s = widget.summary;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: const Color(0xFFEA580B).withOpacity(0.1),
                child: const Icon(Icons.person, color: Color(0xFFEA580B)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.studentName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${widget.admissionNo} • ${widget.batchCode}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              if (s != null)
                TextButton.icon(
                  onPressed: _openSummarySheet,
                  icon: const Icon(Icons.analytics_outlined, size: 18),
                  label: const Text('Summary'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFEA580B),
                  ),
                ),
            ],
          ),
          if (s != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                _statPill(
                  'ASGN',
                  '${(s.assignmentAvgPct ?? 0).toStringAsFixed(0)}%',
                  Colors.blue.shade700,
                ),
                const SizedBox(width: 8),
                _statPill(
                  'MOCK',
                  '${(s.mockAvgPct ?? 0).toStringAsFixed(0)}%',
                  Colors.indigo.shade700,
                ),
                const SizedBox(width: 8),
                _statPill(
                  'OVERALL',
                  '${(s.combinedScore ?? 0).toStringAsFixed(0)}%',
                  const Color(0xFFEA580B),
                ),
                const SizedBox(width: 8),
                _statPill(
                  'RANK',
                  s.batchRank != null ? '#${s.batchRank}' : '--',
                  const Color(0xFF16A34A),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _statPill(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: color.withOpacity(0.8),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _tabChip(0, 'Exams (${_mockExams.length})'),
          const SizedBox(width: 10),
          _tabChip(1, 'School Exams (${_schoolExams.length})'),
        ],
      ),
    );
  }

  Widget _tabChip(int index, String label) {
    final selected = _tabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tabIndex = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFEA580B) : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : const Color(0xFF475569),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMockExamList() {
    if (_mockExams.isEmpty) {
      return const Center(
        child: Text(
          'No exams found for this student.',
          style: TextStyle(color: Color(0xFF64748B)),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadExams,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _mockExams.length,
        itemBuilder: (context, index) {
          final exam = _mockExams[index];
          final examId = (exam['examId'] ?? '').toString();
          final examName = (exam['examName'] ?? 'Mock Exam').toString();
          final obtained = exam['obtainedMarks'] ?? 0;
          final total = exam['totalMarks'] ?? 0;
          final pct = exam['percentage'];
          final rank = exam['rank'];
          final allSections =
              List<Map<String, dynamic>>.from(exam['sectionResults'] ?? []);
          final filteredSections = allSections
              .where((sec) => matchesTeacherSubject(
                    sec,
                    subjectId: widget.selectedSubjectId,
                    subjectName: widget.selectedSubjectName,
                  ))
              .toList();
          final sections =
              filteredSections.isNotEmpty ? filteredSections : allSections;

          return InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => StudentExamResultView(
                    studentId: widget.studentId,
                    admissionNo: widget.admissionNo,
                    studentName: widget.studentName,
                    examId: examId,
                    examName: examName,
                    examPerformance: exam,
                    selectedSubjectId: widget.selectedSubjectId,
                    selectedSubjectName: widget.selectedSubjectName,
                  ),
                ),
              );
            },
            borderRadius: BorderRadius.circular(16),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.indigo.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.assignment_turned_in_outlined,
                          color: Colors.indigo,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              examName,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _formatDate(exam['examDate']),
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: Color(0xFF94A3B8),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _metricBadge(
                        'Score',
                        '$obtained / $total',
                        const Color(0xFF1E293B),
                      ),
                      const SizedBox(width: 8),
                      _metricBadge(
                        'Percent',
                        pct != null ? '${pct.toString()}%' : '--',
                        const Color(0xFFEA580B),
                      ),
                      const SizedBox(width: 8),
                      _metricBadge(
                        'Rank',
                        rank != null ? '#$rank' : '--',
                        const Color(0xFF16A34A),
                      ),
                    ],
                  ),
                  if (sections.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _buildSectionBreakdownTable(sections),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionBreakdownTable(List<Map<String, dynamic>> sections) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
            child: Row(
              children: const [
                Expanded(
                  flex: 3,
                  child: Text(
                    'Subject',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Score',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ),
                SizedBox(
                  width: 34,
                  child: Text(
                    'C',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF16A34A),
                    ),
                  ),
                ),
                SizedBox(
                  width: 34,
                  child: Text(
                    'W',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFDC2626),
                    ),
                  ),
                ),
                SizedBox(
                  width: 34,
                  child: Text(
                    'S',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: Colors.grey.shade200),
          ...sections.map((sec) {
            final sName =
                (sec['subjectName'] ?? sec['sectionId'] ?? '-').toString();
            final sObt = sec['obtainedMarks'] ?? 0;
            final sTot = sec['totalMarks'] ?? 0;
            final correct = sec['correctCount'] ?? 0;
            final wrong = sec['wrongCount'] ?? 0;
            final skipped = sec['skippedCount'] ?? 0;

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.grey.shade200, width: 0.6),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text(
                      sName,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E293B),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      '$sObt / $sTot',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF334155),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 34,
                    child: Text(
                      '$correct',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF16A34A),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 34,
                    child: Text(
                      '$wrong',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFDC2626),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 34,
                    child: Text(
                      '$skipped',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSchoolExamList() {
    if (_schoolExams.isEmpty) {
      return const Center(
        child: Text(
          'No school exams found for this student.',
          style: TextStyle(color: Color(0xFF64748B)),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _schoolExams.length,
      itemBuilder: (context, index) {
        final exam = _schoolExams[index];
        final examId = (exam['examId'] ?? '').toString();
        final examName = (exam['examName'] ?? 'School Exam').toString();
        final allSubjects =
            List<Map<String, dynamic>>.from(exam['subjects'] ?? []);
        final filteredSubjects = allSubjects
            .where((sub) => matchesTeacherSubject(
                  sub,
                  subjectId: widget.selectedSubjectId,
                  subjectName: widget.selectedSubjectName,
                ))
            .toList();
        final subjects =
            filteredSubjects.isNotEmpty ? filteredSubjects : allSubjects;

        return InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => StudentExamResultView(
                  studentId: widget.studentId,
                  admissionNo: widget.admissionNo,
                  studentName: widget.studentName,
                  examId: examId,
                  examName: examName,
                  examPerformance: exam,
                  isSchoolExam: true,
                  selectedSubjectId: widget.selectedSubjectId,
                  selectedSubjectName: widget.selectedSubjectName,
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEA580B).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.school_outlined,
                        color: Color(0xFFEA580B),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            examName,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _formatDate(exam['examDate']),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      exam['percentage'] != null
                          ? '${exam['percentage']}%'
                          : '--',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFEA580B),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: Color(0xFF94A3B8),
                    ),
                  ],
                ),
                if (subjects.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _buildSchoolSubjectsTable(subjects),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSchoolSubjectsTable(List<Map<String, dynamic>> subjects) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
            child: Row(
              children: const [
                Expanded(
                  flex: 3,
                  child: Text(
                    'Subject',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Marks',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ),
                SizedBox(
                  width: 48,
                  child: Text(
                    '%',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: Colors.grey.shade200),
          ...subjects.map((sub) {
            final sName = (sub['subjectName'] ?? '-').toString();
            final obt = sub['obtainedMarks'] ?? 0;
            final maxM = sub['maxMarks'] ?? 0;
            final sPct = sub['percentage'];
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.grey.shade200, width: 0.6),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text(
                      sName,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E293B),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      '$obt / $maxM',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF334155),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 48,
                    child: Text(
                      sPct != null ? '$sPct%' : '--',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFEA580B),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _metricBadge(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
