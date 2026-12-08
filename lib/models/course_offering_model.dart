class CourseOfferingModel {
  final int id;
  final int courseId;
  final String courseCode;
  final String courseName;
  final int credits;
  final int lecturerId;
  final String lecturerName;
  final int? assistantId;
  final String? assistantName;
  final String academicYear;
  final String semester;
  final String classCode;
  final String? room;
  final int maxStudents;
  final int currentEnrolled;
  final double avgAttendance;
  final bool isOpen;

  CourseOfferingModel({
    required this.id,
    required this.courseId,
    required this.courseCode,
    required this.courseName,
    required this.credits,
    required this.lecturerId,
    required this.lecturerName,
    this.assistantId,
    this.assistantName,
    required this.academicYear,
    required this.semester,
    required this.classCode,
    this.room,
    required this.maxStudents,
    required this.currentEnrolled,
    this.avgAttendance = 0.0,
    required this.isOpen,
  });

  factory CourseOfferingModel.fromJson(Map<String, dynamic> json) {
    return CourseOfferingModel(
      id: json['id'] ?? 0,
      courseId: json['courseId'] ?? 0,
      courseCode: json['courseCode'] ?? '',
      courseName: json['courseName'] ?? '',
      credits: json['credits'] ?? 0,
      lecturerId: json['lecturerId'] ?? 0,
      lecturerName: json['lecturerName'] ?? '',
      assistantId: json['assistantId'],
      assistantName: json['assistantName'],
      academicYear: json['academicYear'] ?? '',
      semester: json['semester'] ?? '',
      classCode: json['classCode'] ?? '',
      room: json['room'],
      maxStudents: json['maxStudents'] ?? 0,
      currentEnrolled: json['currentEnrolled'] ?? 0,
      avgAttendance: (json['avgAttendance'] ?? 0).toDouble(),
      isOpen: json['isOpen'] ?? json['open'] ?? false,
    );
  }
}