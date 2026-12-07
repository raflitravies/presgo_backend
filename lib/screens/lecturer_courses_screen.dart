import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/network/api_client.dart';
import '../providers/lecturer_attendance_provider.dart';
import '../models/course_offering_model.dart';
import '../models/schedule_model.dart';
import '../services/schedule_service.dart';
import '../providers/home_provider.dart';
import '../providers/schedule_provider.dart';

class LecturerCoursesScreen extends StatefulWidget {
  const LecturerCoursesScreen({Key? key}) : super(key: key);

  @override
  State<LecturerCoursesScreen> createState() => _LecturerCoursesScreenState();
}

class _LecturerCoursesScreenState extends State<LecturerCoursesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<LecturerAttendanceProvider>(context, listen: false).loadMyOfferings();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF0F172A), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'My Courses',
          style: TextStyle(
            color: Color(0xFF0F172A),
            fontWeight: FontWeight.bold,
            fontSize: 18,
            letterSpacing: -0.3,
          ),
        ),
        centerTitle: false,
      ),
      body: Consumer<LecturerAttendanceProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.offerings.isEmpty) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF0052D4)));
          }

          if (provider.offerings.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.auto_stories_rounded, size: 48, color: Color(0xFFCBD5E1)),
                  SizedBox(height: 12),
                  Text(
                    'No courses found',
                    style: TextStyle(color: Color(0xFF64748B), fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            itemCount: provider.offerings.length,
            itemBuilder: (context, index) {
              final offering = provider.offerings[index];
              return _buildCourseCard(offering);
            },
          );
        },
      ),
    );
  }

  Widget _buildCourseCard(CourseOfferingModel offering) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            blurRadius: 14,
            offset: const Offset(0, 4),
            color: const Color(0xFF0F172A).withOpacity(0.04),
          )
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => Navigator.push(
            context,
            PageRouteBuilder(
              transitionDuration: Duration.zero,
              reverseTransitionDuration: Duration.zero,
              pageBuilder: (_, __, ___) => LecturerCourseDetailScreen(offering: offering),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0052D4).withOpacity(0.09),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.menu_book_rounded, color: Color(0xFF0052D4), size: 26),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        offering.courseName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                          letterSpacing: -0.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${offering.courseCode} • Class ${offering.classCode}',
                        style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEBF3FF),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.people_alt_rounded, size: 12, color: Color(0xFF0052D4)),
                                const SizedBox(width: 4),
                                Text(
                                  '${offering.currentEnrolled}/${offering.maxStudents}',
                                  style: const TextStyle(fontSize: 11, color: Color(0xFF0052D4), fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.school_rounded, size: 12, color: Color(0xFF64748B)),
                                const SizedBox(width: 4),
                                Text(
                                  '${offering.credits} SKS',
                                  style: const TextStyle(fontSize: 11, color: Color(0xFF475569), fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: Color(0xFF94A3B8), size: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ===================================================================
// COURSE DETAIL SCREEN
// ===================================================================

class LecturerCourseDetailScreen extends StatefulWidget {
  final CourseOfferingModel offering;
  const LecturerCourseDetailScreen({Key? key, required this.offering}) : super(key: key);

  @override
  State<LecturerCourseDetailScreen> createState() => _LecturerCourseDetailScreenState();
}

class _LecturerCourseDetailScreenState extends State<LecturerCourseDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ScheduleService _scheduleService = ScheduleService();
  List<ScheduleModel> _schedules = [];
  bool _loadingSchedules = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadSchedules();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadSchedules() async {
    setState(() => _loadingSchedules = true);
    try {
      final schedules = await _scheduleService.getOfferingSchedules(widget.offering.id);
      setState(() => _schedules = schedules);
    } catch (e) {
      // ignore
    } finally {
      setState(() => _loadingSchedules = false);
    }
  }

  Future<void> _confirmDelete(ScheduleModel s) async {
    final isExam = s.type == ScheduleType.EXAM || s.type.toString().contains('EXAM');
    final title = isExam ? 'Delete exam schedule?' : 'Delete reschedule?';
    final message = isExam
        ? '${_formatDate(s.examDate ?? '')}\n\nStudents will no longer see this exam.'
        : 'New: ${_formatDate(s.specificDate ?? '')}\n\nThe original class on '
        '${_formatDate(s.originalDate ?? '')} will be shown again.';

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      await _scheduleService.deleteSchedule(s.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Schedule deleted'), backgroundColor: Colors.green),
      );
      _loadSchedules();
      Provider.of<HomeProvider>(context, listen: false).loadLecturerHomeData();
      Provider.of<ScheduleProvider>(context, listen: false).loadLecturerSchedule();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    }
  }

  TimeOfDay? _parseTimeOfDay(String? timeStr) {
    if (timeStr == null || timeStr.isEmpty) return null;
    final parts = timeStr.split(':');
    if (parts.length < 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  void _showSetExamDialog({ScheduleModel? existing}) {
    final isEdit = existing != null;
    DateTime? selectedDate = existing?.examDate != null ? DateTime.tryParse(existing!.examDate!) : null;
    TimeOfDay? startTime = _parseTimeOfDay(existing?.startTime);
    TimeOfDay? endTime = _parseTimeOfDay(existing?.endTime);
    final roomController = TextEditingController(text: existing?.room ?? '');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: Text(
            isEdit ? 'Edit Exam Schedule' : 'Set Exam Schedule',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDialogDatePicker(
                  icon: Icons.calendar_today_rounded,
                  text: selectedDate != null
                      ? '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}'
                      : 'Select Exam Date',
                  isSelected: selectedDate != null,
                  onTap: () async {
                    final now = DateTime.now();
                    final initial = selectedDate ?? now.add(const Duration(days: 7));
                    final first = initial.isBefore(now) ? initial : now;
                    final date = await showDatePicker(
                      context: ctx,
                      initialDate: initial,
                      firstDate: first,
                      lastDate: now.add(const Duration(days: 180)),
                    );
                    if (date != null) setDialogState(() => selectedDate = date);
                  },
                ),
                const SizedBox(height: 12),
                _buildDialogTimePicker(
                  icon: Icons.access_time_rounded,
                  text: startTime != null
                      ? '${startTime!.hour.toString().padLeft(2, '0')}:${startTime!.minute.toString().padLeft(2, '0')}'
                      : 'Start Time',
                  isSelected: startTime != null,
                  onTap: () async {
                    final time = await showTimePicker(
                      context: ctx,
                      initialTime: startTime ?? const TimeOfDay(hour: 9, minute: 0),
                    );
                    if (time != null) setDialogState(() => startTime = time);
                  },
                ),
                const SizedBox(height: 12),
                _buildDialogTimePicker(
                  icon: Icons.access_time_filled_rounded,
                  text: endTime != null
                      ? '${endTime!.hour.toString().padLeft(2, '0')}:${endTime!.minute.toString().padLeft(2, '0')}'
                      : 'End Time',
                  isSelected: endTime != null,
                  onTap: () async {
                    final time = await showTimePicker(
                      context: ctx,
                      initialTime: endTime ?? const TimeOfDay(hour: 11, minute: 0),
                    );
                    if (time != null) setDialogState(() => endTime = time);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: roomController,
                  style: const TextStyle(fontSize: 14, color: Color(0xFF0F172A)),
                  decoration: InputDecoration(
                    labelText: 'Room (optional)',
                    labelStyle: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                    prefixIcon: const Icon(Icons.location_on_outlined, size: 20, color: Color(0xFF64748B)),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF0052D4))),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
            ),
            ElevatedButton(
              onPressed: () async {
                if (selectedDate == null || startTime == null || endTime == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please fill date and time')),
                  );
                  return;
                }

                Navigator.pop(ctx);

                try {
                  final dateStr =
                      '${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}';
                  final startStr =
                      '${startTime!.hour.toString().padLeft(2, '0')}:${startTime!.minute.toString().padLeft(2, '0')}:00';
                  final endStr =
                      '${endTime!.hour.toString().padLeft(2, '0')}:${endTime!.minute.toString().padLeft(2, '0')}:00';
                  final roomVal = roomController.text.trim();

                  if (isEdit) {
                    await _scheduleService.updateExamSchedule(
                      scheduleId: existing.id,
                      offeringId: widget.offering.id,
                      examDate: dateStr,
                      startTime: startStr,
                      endTime: endStr,
                      room: roomVal,
                    );
                  } else {
                    await _scheduleService.createExamSchedule(
                      widget.offering.id,
                      dateStr,
                      startStr,
                      endStr,
                      roomVal.isEmpty ? null : roomVal,
                    );
                  }

                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(isEdit ? 'Exam schedule updated!' : 'Exam schedule set successfully!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  _loadSchedules();
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0052D4),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: Text(
                isEdit ? 'Save Changes' : 'Set Exam',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showRescheduleDialog({ScheduleModel? existing}) {
    final isEdit = existing != null;
    DateTime? originalDate = existing?.originalDate != null ? DateTime.tryParse(existing!.originalDate!) : null;
    DateTime? newDate = existing?.specificDate != null ? DateTime.tryParse(existing!.specificDate!) : null;
    TimeOfDay? startTime = _parseTimeOfDay(existing?.startTime);
    TimeOfDay? endTime = _parseTimeOfDay(existing?.endTime);
    final roomController = TextEditingController(text: existing?.room ?? '');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: Text(
            isEdit ? 'Edit Reschedule' : 'Reschedule Class',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDialogDatePicker(
                  icon: Icons.event_busy_rounded,
                  text: originalDate != null
                      ? 'Canceled: ${originalDate!.day}/${originalDate!.month}/${originalDate!.year}'
                      : 'Original Date (Canceled)',
                  isSelected: originalDate != null,
                  iconColor: const Color(0xFFFF3B30),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: ctx,
                      initialDate: originalDate ?? DateTime.now(),
                      firstDate: DateTime(2025),
                      lastDate: DateTime.now().add(const Duration(days: 180)),
                    );
                    if (date != null) setDialogState(() => originalDate = date);
                  },
                ),
                const SizedBox(height: 12),
                _buildDialogDatePicker(
                  icon: Icons.event_available_rounded,
                  text: newDate != null
                      ? 'Replacement: ${newDate!.day}/${newDate!.month}/${newDate!.year}'
                      : 'New Date (Replacement)',
                  isSelected: newDate != null,
                  iconColor: const Color(0xFF00C853),
                  onTap: () async {
                    final now = DateTime.now();
                    final initial = newDate ?? now.add(const Duration(days: 1));
                    final first = initial.isBefore(now) ? initial : now;
                    final date = await showDatePicker(
                      context: ctx,
                      initialDate: initial,
                      firstDate: first,
                      lastDate: now.add(const Duration(days: 180)),
                    );
                    if (date != null) setDialogState(() => newDate = date);
                  },
                ),
                const SizedBox(height: 12),
                _buildDialogTimePicker(
                  icon: Icons.access_time_rounded,
                  text: startTime != null
                      ? '${startTime!.hour.toString().padLeft(2, '0')}:${startTime!.minute.toString().padLeft(2, '0')}'
                      : 'Start Time',
                  isSelected: startTime != null,
                  onTap: () async {
                    final time = await showTimePicker(
                      context: ctx,
                      initialTime: startTime ?? const TimeOfDay(hour: 9, minute: 0),
                    );
                    if (time != null) setDialogState(() => startTime = time);
                  },
                ),
                const SizedBox(height: 12),
                _buildDialogTimePicker(
                  icon: Icons.access_time_filled_rounded,
                  text: endTime != null
                      ? '${endTime!.hour.toString().padLeft(2, '0')}:${endTime!.minute.toString().padLeft(2, '0')}'
                      : 'End Time',
                  isSelected: endTime != null,
                  onTap: () async {
                    final time = await showTimePicker(
                      context: ctx,
                      initialTime: endTime ?? const TimeOfDay(hour: 11, minute: 0),
                    );
                    if (time != null) setDialogState(() => endTime = time);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: roomController,
                  style: const TextStyle(fontSize: 14, color: Color(0xFF0F172A)),
                  decoration: InputDecoration(
                    labelText: 'Room',
                    labelStyle: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                    prefixIcon: const Icon(Icons.location_on_outlined, size: 20, color: Color(0xFF64748B)),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFFF8A00))),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
            ),
            ElevatedButton(
              onPressed: () async {
                if (originalDate == null ||
                    newDate == null ||
                    startTime == null ||
                    endTime == null ||
                    roomController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please fill all fields')),
                  );
                  return;
                }

                Navigator.pop(ctx);

                try {
                  final origStr =
                      '${originalDate!.year}-${originalDate!.month.toString().padLeft(2, '0')}-${originalDate!.day.toString().padLeft(2, '0')}';
                  final newStr =
                      '${newDate!.year}-${newDate!.month.toString().padLeft(2, '0')}-${newDate!.day.toString().padLeft(2, '0')}';
                  final startStr =
                      '${startTime!.hour.toString().padLeft(2, '0')}:${startTime!.minute.toString().padLeft(2, '0')}:00';
                  final endStr =
                      '${endTime!.hour.toString().padLeft(2, '0')}:${endTime!.minute.toString().padLeft(2, '0')}:00';
                  final roomVal = roomController.text.trim();

                  if (isEdit) {
                    await _scheduleService.updateRescheduleSchedule(
                      scheduleId: existing.id,
                      offeringId: widget.offering.id,
                      originalDate: origStr,
                      newDate: newStr,
                      startTime: startStr,
                      endTime: endStr,
                      room: roomVal,
                    );
                  } else {
                    await _scheduleService.createRescheduleSchedule(
                      offeringId: widget.offering.id,
                      originalDate: origStr,
                      newDate: newStr,
                      startTime: startStr,
                      endTime: endStr,
                      room: roomVal,
                    );
                  }

                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(isEdit ? 'Reschedule updated!' : 'Reschedule created successfully!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  _loadSchedules();
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF8A00),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: Text(
                isEdit ? 'Save Changes' : 'Reschedule',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDialogDatePicker({
    required IconData icon,
    required String text,
    required bool isSelected,
    required VoidCallback onTap,
    Color iconColor = const Color(0xFF64748B),
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: iconColor),
            const SizedBox(width: 10),
            Text(
              text,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? const Color(0xFF0F172A) : const Color(0xFF94A3B8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDialogTimePicker({
    required IconData icon,
    required String text,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: const Color(0xFF64748B)),
            const SizedBox(width: 10),
            Text(
              text,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? const Color(0xFF0F172A) : const Color(0xFF94A3B8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final examSchedules = _schedules.where((s) => s.type == ScheduleType.EXAM || s.type == 'EXAM').toList();
    final classSchedules = _schedules.where((s) => s.type != ScheduleType.EXAM && s.type != 'EXAM').toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF0F172A), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.offering.courseName,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A), letterSpacing: -0.2),
            ),
            const SizedBox(height: 2),
            Text(
              '${widget.offering.courseCode} • Class ${widget.offering.classCode}',
              style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: Container(
            margin: const EdgeInsets.fromLTRB(20, 4, 20, 10),
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: const Color(0xFF0052D4),
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                    color: const Color(0xFF0052D4).withOpacity(0.25),
                  )
                ],
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelColor: Colors.white,
              unselectedLabelColor: const Color(0xFF64748B),
              labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              tabs: const [Tab(text: 'Schedule'), Tab(text: 'Students')],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Schedule
          _loadingSchedules
              ? const Center(child: CircularProgressIndicator(color: Color(0xFF0052D4)))
              : SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (classSchedules.isNotEmpty) ...[
                  const Text('Class & Reschedule Schedule',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
                  const SizedBox(height: 10),
                  ...classSchedules.map((s) => _buildScheduleCard(s)),
                  const SizedBox(height: 18),
                ],
                if (examSchedules.isNotEmpty) ...[
                  const Text('Exam Schedule',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
                  const SizedBox(height: 10),
                  ...examSchedules.map((s) => _buildScheduleCard(s)),
                ],
                if (_schedules.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(36),
                      child: Column(
                        children: const [
                          Icon(Icons.calendar_today_rounded, size: 40, color: Color(0xFFCBD5E1)),
                          SizedBox(height: 8),
                          Text('No schedules set yet', style: TextStyle(color: Color(0xFF64748B), fontSize: 13, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Tab 2: Students
          _buildStudentsList(),
        ],
      ),
      floatingActionButton: Theme(
        data: Theme.of(context).copyWith(
          popupMenuTheme: PopupMenuThemeData(
            color: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 8,
          ),
        ),
        child: PopupMenuButton<String>(
          offset: const Offset(0, -110),
          onSelected: (value) {
            if (value == 'reschedule') {
              _showRescheduleDialog();
            } else if (value == 'exam') {
              _showSetExamDialog();
            }
          },
          itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
            PopupMenuItem<String>(
              value: 'reschedule',
              child: Row(
                children: const [
                  Icon(Icons.edit_calendar_rounded, color: Color(0xFFFF8A00), size: 20),
                  SizedBox(width: 12),
                  Text(
                    'Reschedule Class',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),
            const PopupMenuDivider(height: 1),
            PopupMenuItem<String>(
              value: 'exam',
              child: Row(
                children: const [
                  Icon(Icons.assignment_outlined, color: Color(0xFF0052D4), size: 20),
                  SizedBox(width: 12),
                  Text(
                    'Set Exam',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),
          ],
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFF0052D4),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0052D4).withOpacity(0.35),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
          ),
        ),
      ),
    );
  }

  Widget _buildScheduleCard(ScheduleModel s) {
    final isExam = s.type == ScheduleType.EXAM || s.type.toString().contains('EXAM');
    final isReschedule = s.type == ScheduleType.RESCHEDULE || s.type.toString().contains('RESCHEDULE');

    final Color badgeColor;
    final Color cardBorderColor;

    if (isReschedule) {
      badgeColor = const Color(0xFFFF8A00); // Orange
      cardBorderColor = const Color(0xFFFF8A00);
    } else if (isExam) {
      badgeColor = const Color(0xFFFF3B30); // Merah
      cardBorderColor = const Color(0xFFFF3B30);
    } else {
      badgeColor = const Color(0xFF0052D4); // Biru Utama
      cardBorderColor = const Color(0xFF0052D4);
    }

    final String displayType = isExam ? 'Exam' : (isReschedule ? 'Reschedule' : 'Class');
    final String startTime = _cleanTime(s.startTime);
    final String endTime = _cleanTime(s.endTime);

    String titleText = s.dayName ?? '-';
    if (isExam) {
      titleText = _formatDate(s.examDate ?? '');
    } else if (isReschedule) {
      titleText = 'New: ${_formatDate(s.specificDate ?? '')}';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            blurRadius: 14,
            offset: const Offset(0, 4),
            color: const Color(0xFF0F172A).withOpacity(0.04),
          )
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(
              width: 5,
              decoration: BoxDecoration(
                color: cardBorderColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(18),
                  bottomLeft: Radius.circular(18),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(startTime, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                  Text(endTime, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: Color(0xFF64748B))),
                ],
              ),
            ),
            Container(width: 1, height: 40, color: const Color(0xFFF1F5F9)),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titleText,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (isReschedule && s.originalDate != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Replaces: ${_formatDate(s.originalDate!)}',
                        style: const TextStyle(fontSize: 11, color: Color(0xFFFF3B30), fontWeight: FontWeight.w600),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: badgeColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            displayType,
                            style: TextStyle(fontSize: 10, color: badgeColor, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Icon(Icons.location_on_outlined, size: 14, color: Color(0xFF64748B)),
                        const SizedBox(width: 4),
                        Text(
                          s.room.isEmpty ? '-' : s.room,
                          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w400),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (isExam || isReschedule)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 20, color: Color(0xFF64748B)),
                      tooltip: 'Edit schedule',
                      onPressed: () {
                        if (isExam) {
                          _showSetExamDialog(existing: s);
                        } else {
                          _showRescheduleDialog(existing: s);
                        }
                      },
                    ),
                    IconButton(
                      tooltip: 'Delete',
                      icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFFF3B30), size: 20),
                      onPressed: () => _confirmDelete(s),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentsList() {
    return FutureBuilder(
      future: _loadEnrolledStudents(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF0052D4)));
        }

        final students = snapshot.data as List<Map<String, dynamic>>? ?? [];

        if (students.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.people_outline_rounded, size: 40, color: Color(0xFFCBD5E1)),
                SizedBox(height: 8),
                Text('No students enrolled', style: TextStyle(color: Color(0xFF64748B), fontSize: 13, fontWeight: FontWeight.w500)),
              ],
            ),
          );
        }

        return ListView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          itemCount: students.length,
          itemBuilder: (context, index) {
            final student = students[index];
            final name = student['studentName'] as String? ?? '?';
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    blurRadius: 12,
                    offset: const Offset(0, 2),
                    color: const Color(0xFF0F172A).withOpacity(0.03),
                  )
                ],
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: const Color(0xFF0052D4).withOpacity(0.1),
                    child: Text(
                      name[0].toUpperCase(),
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0052D4)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          student['studentNimNip'] ?? '-',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00C853).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'ENROLLED',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF00C853)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<List<Map<String, dynamic>>> _loadEnrolledStudents() async {
    try {
      final api = ApiClient();
      final response = await api.get('/enrollments/offering/${widget.offering.id}');
      return (response['data'] as List)
          .map((e) => e as Map<String, dynamic>)
          .toList();
    } catch (e) {
      return [];
    }
  }

  String _cleanTime(String time) {
    if (time.length >= 5) {
      return time.substring(0, 5);
    }
    return time;
  }

  String _formatDate(String date) {
    try {
      final d = DateTime.parse(date);
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
      return '${days[d.weekday - 1]}, ${d.day} ${months[d.month - 1]} ${d.year}';
    } catch (_) {
      return date;
    }
  }
}