import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:path_provider/path_provider.dart';
import 'package:suguna_teachers_app/core/services/auth_service.dart';
import 'package:suguna_teachers_app/core/services/performance_service.dart';
import 'package:suguna_teachers_app/modules/components/app_snackbar.dart';

bool matchesTeacherSubject(
  Map<String, dynamic> item, {
  String? subjectId,
  String? subjectName,
}) {
  final targetId = (subjectId ?? '').trim();
  final targetName = (subjectName ?? '').trim().toLowerCase();
  if (targetId.isEmpty && targetName.isEmpty) return true;

  final rawSubId = item['subjectId'];
  final itemId = (rawSubId is Map ? rawSubId['_id'] ?? rawSubId['id'] : rawSubId)
          ?.toString()
          .trim() ??
      '';
  if (targetId.isNotEmpty && itemId.isNotEmpty && itemId == targetId) {
    return true;
  }

  final itemName = (item['subjectName'] ??
          (rawSubId is Map ? rawSubId['subjectName'] : null) ??
          '')
      .toString()
      .trim()
      .toLowerCase();
  if (targetName.isNotEmpty && itemName.isNotEmpty) {
    if (itemName == targetName ||
        itemName.contains(targetName) ||
        targetName.contains(itemName)) {
      return true;
    }
    if (targetName.startsWith('math') && itemName.startsWith('math')) {
      return true;
    }
  }
  return false;
}

class StudentExamResultView extends StatefulWidget {
  final String studentId;
  final String admissionNo;
  final String studentName;
  final String examId;
  final String examName;
  final Map<String, dynamic>? examPerformance;
  final bool isSchoolExam;
  final String? selectedSubjectId;
  final String? selectedSubjectName;

  const StudentExamResultView({
    super.key,
    required this.studentId,
    required this.admissionNo,
    required this.studentName,
    required this.examId,
    required this.examName,
    this.examPerformance,
    this.isSchoolExam = false,
    this.selectedSubjectId,
    this.selectedSubjectName,
  });

  @override
  State<StudentExamResultView> createState() => _StudentExamResultViewState();
}

class _StudentExamResultViewState extends State<StudentExamResultView> {
  final PerformanceService _performanceService = PerformanceService();
  final AuthService _authService = AuthService();

  bool _loadingQuestions = true;
  String? _questionsError;
  Map<String, dynamic>? _resultData;
  String _selectedSection = 'ALL';

  bool _loadingReport = true;
  String? _reportError;
  String? _reportPdfPath;

  String get _tenantId =>
      (_authService.getUserData()?['tenantId'] ?? '').toString();

  @override
  void initState() {
    super.initState();
    if (!widget.isSchoolExam) {
      _loadQuestionResult();
    } else {
      _loadingQuestions = false;
    }
    _loadPerformanceReport();
  }

  Future<void> _loadQuestionResult() async {
    setState(() {
      _loadingQuestions = true;
      _questionsError = null;
    });
    try {
      final res = await _performanceService.getExamResultWithQuestions(
        entiId: _tenantId,
        examId: widget.examId,
        admissionNo: widget.admissionNo,
      );
      if (res['status'] == true && res['data'] != null) {
        setState(() {
          _resultData = Map<String, dynamic>.from(res['data']);
          _loadingQuestions = false;
        });
      } else {
        setState(() {
          _questionsError =
              (res['message'] ?? 'Unable to load question-wise result')
                  .toString();
          _loadingQuestions = false;
        });
      }
    } catch (e) {
      setState(() {
        _questionsError = 'Failed to load question-wise result: $e';
        _loadingQuestions = false;
      });
    }
  }

  Future<void> _loadPerformanceReport() async {
    setState(() {
      _loadingReport = true;
      _reportError = null;
    });
    try {
      final path = await _performanceService.downloadStudentPerformanceReportPdf(
        entiId: _tenantId,
        studentId: widget.studentId,
        admissionNo: widget.admissionNo,
        reportType: widget.isSchoolExam ? 'school' : 'z7i',
        examIds: [widget.examId],
      );
      setState(() {
        _reportPdfPath = path;
        _loadingReport = false;
      });
    } catch (e) {
      setState(() {
        _reportError = 'Failed to load performance report PDF: $e';
        _loadingReport = false;
      });
    }
  }

  String _sectionDisplayName(String sectionId, List<dynamic> sectionResults) {
    for (final s in sectionResults) {
      if (s is Map && s['sectionId']?.toString() == sectionId) {
        final subj = s['subjectId'];
        if (subj is Map && subj['subjectName'] != null) {
          return subj['subjectName'].toString();
        }
        if (s['subjectName'] != null) return s['subjectName'].toString();
      }
    }
    return sectionId.replaceFirst(RegExp(r'^sec-|^SEC-', caseSensitive: false), '').toUpperCase();
  }

  String _optionLabel(int index) {
    const labels = ['A', 'B', 'C', 'D', 'E', 'F'];
    if (index >= 0 && index < labels.length) return labels[index];
    return '${index + 1}';
  }

  String _formatDurationMs(dynamic msVal) {
    final ms = msVal is num ? msVal.toInt() : int.tryParse(msVal?.toString() ?? '') ?? 0;
    final secs = ms / 1000.0;
    if (secs < 60) return '${secs.toStringAsFixed(1)}s';
    final mins = secs ~/ 60;
    final rem = (secs % 60).round();
    return '${mins}m ${rem}s';
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.examName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                '${widget.studentName} • ${widget.admissionNo}',
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
          backgroundColor: const Color(0xFF6D28D9),
          foregroundColor: Colors.white,
          bottom: TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(
                icon: Icon(
                  widget.isSchoolExam ? Icons.subject_outlined : Icons.quiz_outlined,
                  size: 18,
                ),
                text: widget.isSchoolExam ? 'Subject Marks' : 'Question-wise',
              ),
              const Tab(
                icon: Icon(Icons.assessment_outlined, size: 18),
                text: 'Performance Report',
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            widget.isSchoolExam
                ? _buildSchoolSubjectsTab()
                : _buildQuestionWiseTab(),
            _buildPerformanceReportTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildSchoolSubjectsTab() {
    final exam = widget.examPerformance ?? {};
    final allSubjects = List<Map<String, dynamic>>.from(exam['subjects'] ?? []);
    final filtered = allSubjects
        .where((s) => matchesTeacherSubject(
              s,
              subjectId: widget.selectedSubjectId,
              subjectName: widget.selectedSubjectName,
            ))
        .toList();
    final subjects = filtered.isNotEmpty ? filtered : allSubjects;
    final pct = exam['percentage'];

    if (subjects.isEmpty) {
      return const Center(
        child: Text(
          'No subject marks available for this school exam.',
          style: TextStyle(color: Color(0xFF64748B)),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Overall Percentage',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF475569),
                ),
              ),
              Text(
                pct != null ? '$pct%' : '--',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFEA580B),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: const [
                    Expanded(
                      flex: 3,
                      child: Text(
                        'Subject',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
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
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 56,
                      child: Text(
                        '%',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 48,
                      child: Text(
                        'Grade',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: Colors.grey.shade200),
              ...subjects.map((sub) {
                final name = (sub['subjectName'] ?? '-').toString();
                final obt = sub['obtainedMarks'] ?? 0;
                final maxM = sub['maxMarks'] ?? 0;
                final sPct = sub['percentage'];
                final grade = (sub['grade'] ?? '--').toString();
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Colors.grey.shade100),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(
                          name,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          '$obt / $maxM',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF334155),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 56,
                        child: Text(
                          sPct != null ? '$sPct%' : '--',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFEA580B),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 48,
                        child: Text(
                          grade,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionWiseTab() {
    if (_loadingQuestions) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_questionsError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_questionsError!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loadQuestionResult,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final data = _resultData ?? {};
    final allAnswers = List<Map<String, dynamic>>.from(data['answers'] ?? []);
    final sectionResults = List<dynamic>.from(data['sectionResults'] ?? []);

    final matchingSectionIds = <String>{};
    for (final s in sectionResults) {
      if (s is Map) {
        final secMap = Map<String, dynamic>.from(s);
        if (matchesTeacherSubject(
          secMap,
          subjectId: widget.selectedSubjectId,
          subjectName: widget.selectedSubjectName,
        )) {
          final sid = (secMap['sectionId'] ?? '').toString();
          if (sid.isNotEmpty) matchingSectionIds.add(sid);
        }
      }
    }

    final answers = matchingSectionIds.isNotEmpty
        ? allAnswers
            .where((a) =>
                matchingSectionIds.contains((a['sectionId'] ?? '').toString()))
            .toList()
        : allAnswers;

    int correctCount = 0;
    int wrongCount = 0;
    int skippedCount = 0;
    final sectionIds = <String>{};

    for (final a in answers) {
      final sid = (a['sectionId'] ?? 'unknown').toString();
      sectionIds.add(sid);
      if (a['isSkipped'] == true) {
        skippedCount++;
      } else if (a['isCorrect'] == true) {
        correctCount++;
      } else {
        wrongCount++;
      }
    }

    final filteredAnswers = _selectedSection == 'ALL'
        ? answers
        : answers
            .where((a) => (a['sectionId'] ?? '').toString() == _selectedSection)
            .toList();

    return RefreshIndicator(
      onRefresh: _loadQuestionResult,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildResultSummaryCard(
            data: data,
            correct: correctCount,
            wrong: wrongCount,
            skipped: skippedCount,
          ),
          if (sectionIds.length > 1) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _sectionFilterChip('ALL', 'All (${answers.length})'),
                  ...sectionIds.map(
                    (sid) => _sectionFilterChip(
                      sid,
                      _sectionDisplayName(sid, sectionResults),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          if (filteredAnswers.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Text('No questions found in this section.'),
              ),
            )
          else
            ...List.generate(filteredAnswers.length, (idx) {
              return _buildQuestionCard(
                filteredAnswers[idx],
                idx + 1,
                sectionResults,
              );
            }),
        ],
      ),
    );
  }

  Widget _buildResultSummaryCard({
    required Map<String, dynamic> data,
    required int correct,
    required int wrong,
    required int skipped,
  }) {
    final obtained = data['obtainedMarks'] ?? 0;
    final total = data['totalMarks'] ?? 0;
    final rank = data['rank'];
    final percentile = data['percentile'];
    final timeTaken = data['timeTaken'];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _summaryMetric('Score', '$obtained / $total', const Color(0xFF6D28D9)),
              _summaryMetric('Rank', rank != null ? '#$rank' : '--', const Color(0xFFEA580B)),
              _summaryMetric(
                'Percentile',
                percentile != null ? '$percentile%' : '--',
                Colors.indigo,
              ),
              _summaryMetric(
                'Time',
                timeTaken != null ? _formatDurationMs(timeTaken) : '--',
                const Color(0xFF475569),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              _statusCountPill('Correct', correct, const Color(0xFF16A34A)),
              const SizedBox(width: 8),
              _statusCountPill('Wrong', wrong, const Color(0xFFDC2626)),
              const SizedBox(width: 8),
              _statusCountPill('Skipped', skipped, const Color(0xFFD97706)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryMetric(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusCountPill(String label, int count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$count',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionFilterChip(String sectionId, String label) {
    final selected = _selectedSection == sectionId;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => setState(() => _selectedSection = sectionId),
        selectedColor: const Color(0xFF6D28D9),
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: selected ? Colors.white : const Color(0xFF475569),
        ),
      ),
    );
  }

  Widget _buildQuestionCard(
    Map<String, dynamic> q,
    int displayIndex,
    List<dynamic> sectionResults,
  ) {
    final bool isSkipped = q['isSkipped'] == true;
    final dynamic isCorrectVal = q['isCorrect'];
    final bool isCorrect = !isSkipped && isCorrectVal == true;
    final bool isWrong = !isSkipped && isCorrectVal == false;

    final Color statusColor = isSkipped
        ? const Color(0xFFD97706)
        : isCorrect
            ? const Color(0xFF16A34A)
            : isWrong
                ? const Color(0xFFDC2626)
                : Colors.blue;
    final String statusText = isSkipped
        ? 'SKIPPED'
        : isCorrect
            ? 'CORRECT'
            : isWrong
                ? 'INCORRECT'
                : 'PARTIAL';

    final marks = q['marksAwarded'] ?? 0;
    final marksText = (marks is num && marks >= 0) ? '+$marks' : '$marks';
    final sectionName =
        _sectionDisplayName((q['sectionId'] ?? '').toString(), sectionResults);
    final difficulty = (q['difficulty'] ?? 'Medium').toString();
    final timeStr = _formatDurationMs(q['timeTaken']);
    final questionHtml = (q['questionHtml'] ?? '').toString();
    final options = List<dynamic>.from(q['questionOptions'] ?? []);
    final answerRaw = q['answerRaw']?.toString();
    final correctAnswer = q['correctAnswer']?.toString();
    final solutionHtml = q['solutionHtml']?.toString();
    final passage = q['passage'] is Map ? q['passage'] as Map : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statusColor.withOpacity(0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.06),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(15)),
            ),
            child: Row(
              children: [
                Text(
                  'Q$displayIndex',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    sectionName,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF475569),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '• $difficulty • $timeStr',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '$statusText ($marksText)',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (passage != null &&
                    (passage['passageHtml'] ?? '').toString().isNotEmpty) ...[
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: HtmlWidget(passage['passageHtml'].toString()),
                  ),
                ],
                if (questionHtml.isNotEmpty)
                  HtmlWidget(
                    questionHtml,
                    textStyle: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                const SizedBox(height: 12),
                if (options.isNotEmpty)
                  ...List.generate(options.length, (optIdx) {
                    final opt = options[optIdx] is Map
                        ? options[optIdx] as Map
                        : <String, dynamic>{};
                    final label = _optionLabel(optIdx);
                    final textHtml = (opt['textHtml'] ?? opt['text'] ?? '').toString();
                    final optIsCorrect = opt['isCorrect'] == true ||
                        (correctAnswer != null &&
                            correctAnswer.toUpperCase() == label);
                    final optIsSelected =
                        answerRaw != null && answerRaw.toUpperCase() == label;

                    Color borderColor = Colors.grey.shade200;
                    Color bgColor = Colors.white;
                    IconData? trailingIcon;
                    Color? iconColor;

                    if (optIsCorrect) {
                      borderColor = const Color(0xFF16A34A);
                      bgColor = const Color(0xFF16A34A).withOpacity(0.08);
                      trailingIcon = Icons.check_circle;
                      iconColor = const Color(0xFF16A34A);
                    } else if (optIsSelected && !optIsCorrect) {
                      borderColor = const Color(0xFFDC2626);
                      bgColor = const Color(0xFFDC2626).withOpacity(0.08);
                      trailingIcon = Icons.cancel;
                      iconColor = const Color(0xFFDC2626);
                    }

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: borderColor),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: optIsSelected
                                  ? (optIsCorrect
                                      ? const Color(0xFF16A34A)
                                      : const Color(0xFFDC2626))
                                  : const Color(0xFFF1F5F9),
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              label,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: optIsSelected
                                    ? Colors.white
                                    : const Color(0xFF475569),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: HtmlWidget(textHtml)),
                          if (trailingIcon != null)
                            Icon(trailingIcon, color: iconColor, size: 18),
                        ],
                      ),
                    );
                  })
                else ...[
                  Row(
                    children: [
                      Expanded(
                        child: _answerBox(
                          'Your Answer',
                          answerRaw ?? '---',
                          isCorrect
                              ? const Color(0xFF16A34A)
                              : isWrong
                                  ? const Color(0xFFDC2626)
                                  : const Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _answerBox(
                          'Correct Answer',
                          correctAnswer ?? '---',
                          const Color(0xFF16A34A),
                        ),
                      ),
                    ],
                  ),
                ],
                if (solutionHtml != null && solutionHtml.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Material(
                    color: Colors.transparent,
                    child: ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      title: const Text(
                        'View Solution',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF6D28D9),
                        ),
                      ),
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: HtmlWidget(solutionHtml),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _answerBox(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _downloadPdfToDevice() async {
    if (_reportPdfPath == null || _reportPdfPath!.isEmpty) return;
    try {
      final src = File(_reportPdfPath!);
      if (!await src.exists()) {
        AppSnackbar.show('PDF file not ready yet', type: SnackType.error);
        return;
      }

      Directory? targetDir;
      if (Platform.isAndroid) {
        final extDownloads = Directory('/storage/emulated/0/Download');
        if (await extDownloads.exists()) {
          targetDir = extDownloads;
        } else {
          targetDir = await getExternalStorageDirectory();
        }
      }
      targetDir ??= await getDownloadsDirectory();
      targetDir ??= await getApplicationDocumentsDirectory();

      final safeName = widget.studentName.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
      final safeAdm = widget.admissionNo.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
      final safeExam = widget.examName.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
      final destPath = '${targetDir.path}/${safeName}_${safeAdm}_$safeExam.pdf';
      await src.copy(destPath);

      AppSnackbar.show(
        'Saved to ${targetDir.path.contains('Download') ? 'Downloads' : targetDir.path}',
        type: SnackType.success,
      );
    } catch (e) {
      AppSnackbar.show('Download failed: $e', type: SnackType.error);
    }
  }

  Widget _buildPerformanceReportTab() {
    if (_loadingReport) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_reportError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_reportError!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loadPerformanceReport,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }
    if (_reportPdfPath == null || _reportPdfPath!.isEmpty) {
      return const Center(
        child: Text('No performance report PDF available.'),
      );
    }

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
          ),
          child: Row(
            children: [
              const Icon(Icons.picture_as_pdf, color: Color(0xFFDC2626), size: 20),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Performance Report PDF',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: _downloadPdfToDevice,
                icon: const Icon(Icons.download_rounded, size: 18),
                label: const Text('Download'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6D28D9),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: PDFView(
            filePath: _reportPdfPath!,
            enableSwipe: true,
            swipeHorizontal: false,
            autoSpacing: true,
            pageFling: true,
            onError: (err) {
              setState(() => _reportError = 'PDF render error: $err');
            },
          ),
        ),
      ],
    );
  }
}
