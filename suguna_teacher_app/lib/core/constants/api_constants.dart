class ApiConstants {
  // Base URL
  // static const String baseUrl = 'http://143.110.182.180:3012/api/crm';
  // static const String baseUrl = 'http://143.110.191.245:3012/api/crm';
  // static const String baseUrl = 'http://192.168.1.161:3012/api/crm';
  static const String baseUrl = 'http://139.59.74.100:3012/api/crm';


  // Authentication Endpoints
  static const String login = '/ims/user/login';

  // Subject Endpoints
  static const String listSubjects = '/ims/subject/list';

  // Batch Endpoints
  static const String listBatches = '/batch/list';

  // Assignment Endpoints
  static const String getEnabledTopics = '/assignment/topic/enablestatus';
  static const String getEnabledTestsByTopic =
      '/assignment/enabled/tests/by-topic';
  static const String listAssignments = '/assignment/list';
  static const String enableAssignmentsToBatch = '/assignment/enableto/batch';
  static const String disableAssignmentsToBatch = '/assignment/disableto/batch';

  // Attendance Endpoints
  static const String getStaffSchedule = '/attendance/schedule/staff';
  static const String getStudentListForAttendance = '/attendance/students/list';
  static const String markAttendance = '/attendance/mark';
  static const String attendancePending = '/attendance/pending';
  static const String attendanceAbsentees = '/attendance/absentees';

  static const String phasePlan = '/institue/phase/list';


  //Performace batchreport
  static const String studentPerformanceApi = '/institue/student/performance/getbatch';



  //Task endPoints
  static const String taskList = '/teacher/task/list?page=1&limit=100';



}
