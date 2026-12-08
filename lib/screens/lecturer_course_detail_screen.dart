import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/network/api_client.dart';
import '../models/schedule_model.dart';
import '../models/attendance_model.dart';
import '../models/chat_model.dart';
import '../models/course_offering_model.dart';
import '../providers/lecturer_attendance_provider.dart';
import '../providers/chat_provider.dart';
import 'lecturer_attendance_screen.dart';
import 'lecturer_chat_screen.dart';

class LecturerCourseDetailScreen extends StatefulWidget {
  final ScheduleModel schedule;

  const LecturerCourseDetailScreen({Key? key, required this.schedule}) : super(key: key);

  @override
  State<LecturerCourseDetailScreen> createState() => _LecturerCourseDetailScreenState();
}

class _LecturerCourseDetailScreenState extends State<LecturerCourseDetailScreen> {
  final Color _bgColor = const Color(0xFFF4F7FA);
  final ApiClient _api = ApiClient();
  CourseOfferingModel? _offeringDetail;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<LecturerAttendanceProvider>(context, listen: false)
          .loadSessionsByOffering(widget.schedule.offeringId);
      _loadOfferingDetail();
    });
  }

  Future<void> _loadOfferingDetail() async {
    try {
      final res = await _api.get('/courses/offerings/${widget.schedule.offeringId}');
      if (res['data'] != null && mounted) {
        setState(() {
          _offeringDetail = CourseOfferingModel.fromJson(res['data']);
        });
      }
    } catch (_) {}
  }

  void _showOpenSessionDialog() {
    final topicController = TextEditingController();
    DateTime selectedDate = DateTime.now();

    final provider = Provider.of<LecturerAttendanceProvider>(context, listen: false);
    int weekNumber = provider.sessions.length + 1;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: const Text(
            'Open Attendance Session',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFEBF3FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Teaching Week: ',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF0052D4)),
                    ),
                    Text(
                      '$weekNumber',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0052D4)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () async {
                  final date = await showDatePicker(
                    context: ctx,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now().subtract(const Duration(days: 7)),
                    lastDate: DateTime.now().add(const Duration(days: 7)),
                  );
                  if (date != null) setDialogState(() => selectedDate = date);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_rounded, size: 18, color: Color(0xFF64748B)),
                      const SizedBox(width: 10),
                      Text(
                        '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                        style: const TextStyle(fontSize: 14, color: Color(0xFF0F172A), fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: topicController,
                style: const TextStyle(fontSize: 14, color: Color(0xFF0F172A)),
                decoration: InputDecoration(
                  labelText: 'Topic (optional)',
                  labelStyle: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF0052D4)),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
            ),
            Consumer<LecturerAttendanceProvider>(
              builder: (context, prov, _) => ElevatedButton(
                onPressed: prov.isCreating
                    ? null
                    : () async {
                  Navigator.pop(ctx);

                  final dateStr =
                      '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}';

                  final success = await prov.createSession(
                    widget.schedule.offeringId,
                    dateStr,
                    weekNumber,
                    topicController.text.trim().isEmpty ? null : topicController.text.trim(),
                  );

                  if (!mounted) return;

                  if (success) {
                    _loadOfferingDetail();
                  }

                  final createdPin = prov.sessions.isNotEmpty ? prov.sessions.first.pin : null;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        success
                            ? 'Session opened successfully! ${createdPin != null ? 'PIN: $createdPin' : ''}'
                            : prov.errorMessage ?? 'Failed to open session',
                      ),
                      backgroundColor: success ? const Color(0xFF00C853) : const Color(0xFFFF3B30),
                      duration: const Duration(seconds: 4),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0052D4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: prov.isCreating
                    ? const SizedBox(
                  height: 16,
                  width: 16,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                )
                    : const Text('Open Session', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openCourseChat() async {
    final chatProv = Provider.of<ChatProvider>(context, listen: false);
    await chatProv.loadRooms();

    final rooms = chatProv.rooms;
    ChatRoomModel? targetRoom;

    for (var r in rooms) {
      if (r.offeringId == widget.schedule.offeringId) {
        targetRoom = r;
        break;
      }
    }
    targetRoom ??= rooms.isNotEmpty ? rooms.first : null;

    if (!mounted) return;

    if (targetRoom != null) {
      Navigator.push(
        context,
        PageRouteBuilder(
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (_, __, ___) => LecturerChatRoomScreen(room: targetRoom!),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chat room for this course is not available yet.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.schedule;

    return Scaffold(
      backgroundColor: _bgColor,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              _buildHeaderWithFloatingCard(s),
              const SizedBox(height: 50),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    _buildOverviewCard(),
                    const SizedBox(height: 12),
                    _buildQuickActionButtons(),
                    const SizedBox(height: 16),
                    _buildSessionsListSection(),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderWithFloatingCard(ScheduleModel s) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(12, 44, 20, 85),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF0052D4),
                Color(0xFF4364F7),
                Color(0xFF6FB1FC),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
          ),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(width: 4),
              const Text(
                'Course Management',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
        ),
        Positioned(
          bottom: -40,
          left: 20,
          right: 20,
          child: _buildCourseHeaderCard(s),
        ),
      ],
    );
  }

  Widget _buildCourseHeaderCard(ScheduleModel s) {
    final classCode = s.classCode.isNotEmpty ? s.classCode : 'K1';
    final dayName = _getDayName(s.dayOfWeek);
    final timeStr = '${s.startTime} - ${s.endTime}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            blurRadius: 20,
            offset: const Offset(0, 8),
            color: const Color(0xFF003882).withOpacity(0.1),
          )
        ],
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$classCode - ${s.courseName}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0052D4).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      s.type.name,
                      style: const TextStyle(fontSize: 11, color: Color(0xFF0052D4), fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.circle, size: 4, color: Color(0xFF94A3B8)),
                  const SizedBox(width: 8),
                  Text(
                    '${s.credit} credits  |  $dayName',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.access_time_rounded, size: 14, color: Color(0xFF64748B)),
                  const SizedBox(width: 4),
                  Text(
                    timeStr,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(width: 14),
                  const Icon(Icons.location_on_outlined, size: 14, color: Color(0xFF64748B)),
                  const SizedBox(width: 4),
                  Text(
                    s.room.isEmpty ? '-' : s.room,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: InkWell(
              onTap: _openCourseChat,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: const Color(0xFFEBF3FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.chat_bubble_outline_rounded, size: 18, color: Color(0xFF0052D4)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewCard() {
    return Consumer<LecturerAttendanceProvider>(
      builder: (context, provider, _) {
        final sessionCount = provider.sessions.length;
        final studentStr = _offeringDetail != null ? '${_offeringDetail!.currentEnrolled}' : '-';
        final avgStr = _offeringDetail != null
            ? '${_offeringDetail!.avgAttendance.toStringAsFixed(0)}%'
            : '-';

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                blurRadius: 14,
                offset: const Offset(0, 3),
                color: const Color(0xFF0F172A).withOpacity(0.04),
              )
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(Icons.groups_rounded, studentStr, 'Students'),
              Container(width: 1, height: 30, color: const Color(0xFFE2E8F0)),
              _buildStatItem(Icons.pie_chart_rounded, avgStr, 'Avg. Attendance'),
              Container(width: 1, height: 30, color: const Color(0xFFE2E8F0)),
              _buildStatItem(Icons.event_repeat_rounded, '$sessionCount/16', 'Sessions'),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF0052D4), size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
      ],
    );
  }

  Widget _buildQuickActionButtons() {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF0052D4),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 0,
        ),
        onPressed: _showOpenSessionDialog,
        icon: const Icon(Icons.qr_code_scanner_rounded, color: Colors.white, size: 18),
        label: const Text(
          'Open Attendance Session',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildSessionsListSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            blurRadius: 14,
            offset: const Offset(0, 3),
            color: const Color(0xFF0F172A).withOpacity(0.04),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Attendance Sessions',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 12),
          Consumer<LecturerAttendanceProvider>(
            builder: (context, provider, _) {
              if (provider.isLoading) {
                return const Center(child: CircularProgressIndicator(color: Color(0xFF0052D4)));
              }

              if (provider.sessions.isEmpty) {
                return Container(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  width: double.infinity,
                  child: const Column(
                    children: [
                      Icon(Icons.event_note_rounded, size: 36, color: Color(0xFFCBD5E1)),
                      SizedBox(height: 8),
                      Text('No attendance session created yet', style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
                    ],
                  ),
                );
              }

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: provider.sessions.length,
                itemBuilder: (context, index) {
                  final session = provider.sessions[index];
                  return _buildSessionCard(session);
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSessionCard(AttendanceSessionModel session) {
    final isOpen = session.isOpen;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () async {
            await Navigator.push(
              context,
              PageRouteBuilder(
                transitionDuration: Duration.zero,
                reverseTransitionDuration: Duration.zero,
                pageBuilder: (_, __, ___) => LecturerSessionDetailScreen(
                  session: session,
                  offering: _offeringDetail ??
                      CourseOfferingModel(
                        id: widget.schedule.offeringId,
                        courseId: 0,
                        courseCode: widget.schedule.courseCode,
                        courseName: widget.schedule.courseName,
                        classCode: widget.schedule.classCode,
                        credits: widget.schedule.credit,
                        academicYear: '',
                        semester: '',
                        isOpen: true,
                        lecturerId: 0,
                        lecturerName: '',
                        maxStudents: 0,
                        currentEnrolled: 0,
                      ),
                ),
              ),
            );
            if (mounted) {
              _loadOfferingDetail();
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: isOpen ? const Color(0xFF00C853).withOpacity(0.12) : const Color(0xFF64748B).withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isOpen ? Icons.check_circle_outline_rounded : Icons.lock_outline_rounded,
                    color: isOpen ? const Color(0xFF00C853) : const Color(0xFF64748B),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Week ${session.weekNumber} ${session.topic != null ? '- ${session.topic}' : ''}',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'PIN: ${session.pin ?? '-'}',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF0052D4)),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isOpen ? const Color(0xFF00C853).withOpacity(0.1) : const Color(0xFF64748B).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    isOpen ? 'OPEN' : 'CLOSED',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: isOpen ? const Color(0xFF00C853) : const Color(0xFF64748B),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getDayName(int? dayOfWeek) {
    if (dayOfWeek == null) return 'Thursday';
    final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[(dayOfWeek - 1).clamp(0, 6)];
  }
}