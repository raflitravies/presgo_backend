import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/schedule_model.dart';
import '../models/attendance_model.dart';
import '../models/chat_model.dart';
import '../providers/attendance_provider.dart';
import '../providers/chat_provider.dart';
import 'chat_screen.dart';

class CourseDetailScreen extends StatefulWidget {
  final ScheduleModel schedule;

  const CourseDetailScreen({Key? key, required this.schedule}) : super(key: key);

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  final Color _bgColor = const Color(0xFFF4F7FA);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final attendanceProvider = Provider.of<AttendanceProvider>(context, listen: false);
      attendanceProvider.loadMySummary();
      attendanceProvider.loadMyRecordsByOffering(widget.schedule.offeringId);
    });
  }

  Future<void> _openCourseChat() async {
    final chatProv = Provider.of<ChatProvider>(context, listen: false);

    ChatRoomModel? findRoom() {
      for (final r in chatProv.rooms) {
        if (r.offeringId == widget.schedule.offeringId) {
          return r;
        }
      }
      return null;
    }

    ChatRoomModel? targetRoom = findRoom();
    if (targetRoom == null) {
      await chatProv.loadRooms();
      targetRoom = findRoom();
    }

    if (!mounted) return;

    if (targetRoom != null) {
      chatProv.clearMessages();
      await Navigator.push(
        context,
        PageRouteBuilder(
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (_, __, ___) => ChatRoomScreen(room: targetRoom!),
        ),
      );
      if (!mounted) return;
      chatProv.loadRooms();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chat room for this course is not available yet.')),
      );
    }
  }

  void _showRecapSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.65,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (_, scrollController) {
            return Consumer<AttendanceProvider>(
              builder: (context, provider, _) {
                return Column(
                  children: [
                    const SizedBox(height: 12),
                    Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEBF3FF),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.receipt_long_rounded, color: Color(0xFF0052D4), size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Attendance Recap - ${widget.schedule.courseName}',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Divider(color: Color(0xFFF1F5F9)),
                    Expanded(
                      child: provider.isLoading
                          ? const Center(child: CircularProgressIndicator(color: Color(0xFF0052D4)))
                          : provider.records.isEmpty
                          ? const Center(
                        child: Text('No attendance records found', style: TextStyle(color: Color(0xFF64748B))),
                      )
                          : ListView.builder(
                        controller: scrollController,
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        itemCount: provider.records.length,
                        itemBuilder: (context, index) {
                          final r = provider.records[index];
                          return _buildRecordItem(r);
                        },
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildRecordItem(AttendanceRecordModel r) {
    Color statusColor;
    IconData statusIcon;
    switch (r.status) {
      case 'PRESENT':
        statusColor = const Color(0xFF00C853);
        statusIcon = Icons.check_circle_rounded;
        break;
      case 'SICK':
        statusColor = const Color(0xFFFF8A00);
        statusIcon = Icons.sick_rounded;
        break;
      case 'EXCUSED':
        statusColor = const Color(0xFF0052D4);
        statusIcon = Icons.event_busy_rounded;
        break;
      default:
        statusColor = const Color(0xFFFF3B30);
        statusIcon = Icons.cancel_rounded;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(statusIcon, color: statusColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Week ${r.weekNumber}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                if (r.checkedAt != null)
                  Text(
                    'Checked at: ${r.checkedAt!.length >= 16 ? r.checkedAt!.substring(11, 16) : r.checkedAt!}',
                    style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                  ),
                if (r.note != null && r.note!.isNotEmpty)
                  Text(r.note!, style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              r.status == 'EXCUSED' ? 'Permit' : r.status,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: statusColor),
            ),
          ),
        ],
      ),
    );
  }

  void _showCheckInDialog(AttendanceSummaryModel currentSummary) async {
    final pinController = TextEditingController();
    final provider = Provider.of<AttendanceProvider>(context, listen: false);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator(color: Color(0xFF0052D4))),
    );

    final activeSessions = await provider.getActiveSessionsByOffering(widget.schedule.offeringId);

    if (!mounted) return;
    Navigator.pop(context);

    AttendanceSessionModel? selectedSession = activeSessions.isNotEmpty ? activeSessions.first : null;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            widget.schedule.courseName,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (activeSessions.isEmpty)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF3B30).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFF3B30).withOpacity(0.3)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: Color(0xFFFF3B30), size: 18),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'No open session available. Please wait for your lecturer to open attendance.',
                          style: TextStyle(color: Color(0xFFFF3B30), fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                DropdownButtonFormField<AttendanceSessionModel>(
                  value: selectedSession,
                  decoration: InputDecoration(
                    labelText: 'Select Session',
                    prefixIcon: const Icon(Icons.event_available_rounded, color: Color(0xFF0052D4), size: 20),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                  items: activeSessions.map((session) {
                    return DropdownMenuItem<AttendanceSessionModel>(
                      value: session,
                      child: Text(
                        'Week ${session.weekNumber}${session.topic != null ? ' - ${session.topic}' : ''}',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setDialogState(() {
                      selectedSession = val;
                    });
                  },
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: pinController,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: 'Enter PIN',
                    hintText: '6-digit PIN from lecturer',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    counterText: '',
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B))),
            ),
            if (activeSessions.isNotEmpty)
              Consumer<AttendanceProvider>(
                builder: (context, prov, _) => ElevatedButton(
                  onPressed: prov.isChecking
                      ? null
                      : () async {
                    if (selectedSession == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please select a session')),
                      );
                      return;
                    }
                    if (pinController.text.length != 6) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('PIN must be 6 digits')),
                      );
                      return;
                    }

                    Navigator.pop(ctx);

                    final success = await prov.checkInWithPin(
                      selectedSession!.id,
                      pinController.text,
                    );

                    if (!mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(success
                            ? 'Check-in successful! ✓'
                            : prov.errorMessage ?? 'Check-in failed'),
                        backgroundColor: success ? const Color(0xFF00C853) : const Color(0xFFFF3B30),
                      ),
                    );

                    if (success) {
                      await prov.loadMyRecordsByOffering(widget.schedule.offeringId);
                      await prov.loadMySummary();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0052D4),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  ),
                  child: prov.isChecking
                      ? const SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                      : const Text('Present', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
          ],
        ),
      ),
    );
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
              // Header Gradient Electric Blue + Floating Card Putih
              _buildHeaderWithFloatingCard(s),
              const SizedBox(height: 10),
              // Detail Information Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Consumer<AttendanceProvider>(
                  builder: (context, attendanceProv, _) {
                    final currentSummary = attendanceProv.summary.firstWhere(
                          (item) => item.offeringId == s.offeringId,
                      orElse: () => AttendanceSummaryModel(
                        offeringId: s.offeringId,
                        courseCode: s.courseCode,
                        courseName: s.courseName,
                        classCode: s.classCode,
                        totalSessions: 0,
                        totalPresent: 0,
                        totalAbsent: 0,
                        totalSick: 0,
                        totalExcused: 0,
                        attendancePercentage: 0.0,
                      ),
                    );

                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                            color: const Color(0xFF0F172A).withOpacity(0.04),
                          )
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Lecturer', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A))),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFEBF3FF),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.person_rounded, size: 20, color: Color(0xFF0052D4)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  s.lecturerName.isNotEmpty ? s.lecturerName : 'Lecturer Name',
                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          const Text('Assistant', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A))),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFF1F5F9),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.person_outline_rounded, size: 20, color: Color(0xFF94A3B8)),
                              ),
                              const SizedBox(width: 12),
                              const Text('N/A', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF64748B))),
                            ],
                          ),
                          const SizedBox(height: 22),
                          const Text('Attendance', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A))),
                          const SizedBox(height: 12),

                          // PANEL REKAP KELAS DENGAN RADIAL PROGRESS RING
                          _buildAttendancePanel(currentSummary),

                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0052D4),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                elevation: 0,
                              ),
                              onPressed: () => _showCheckInDialog(currentSummary),
                              child: const Text(
                                'Presence',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAttendancePanel(AttendanceSummaryModel currentSummary) {
    final percentageInt = currentSummary.attendancePercentage.toInt();
    final progressColor = percentageInt >= 80
        ? const Color(0xFF00C853)
        : (percentageInt >= 60 ? const Color(0xFFFF8A00) : const Color(0xFFFF3B30));

    return GestureDetector(
      onTap: _showRecapSheet,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 52,
                  height: 52,
                  child: CircularProgressIndicator(
                    value: currentSummary.totalSessions > 0
                        ? (currentSummary.totalPresent / currentSummary.totalSessions).clamp(0.0, 1.0)
                        : 0,
                    strokeWidth: 5,
                    backgroundColor: const Color(0xFFE2E8F0),
                    color: progressColor,
                  ),
                ),
                Text(
                  '$percentageInt%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: progressColor,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Class Attendance',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      _buildMiniBadge('${currentSummary.totalSessions} Sessions', const Color(0xFF64748B)),
                      _buildMiniBadge('${currentSummary.totalPresent} Present', const Color(0xFF00C853)),
                      _buildMiniBadge('${currentSummary.totalAbsent} Absent', const Color(0xFFFF3B30)),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF94A3B8), size: 22),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color),
      ),
    );
  }

  Widget _buildHeaderWithFloatingCard(ScheduleModel s) {
    return Stack(
      children: [
        // Header Background Gradient
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 50),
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
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 20, 90),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'Course Detail',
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
          ),
        ),

        // Floating Card Putih Informasi Matakuliah
        Positioned(
          bottom: 0,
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

  String _getDayName(int? dayOfWeek) {
    if (dayOfWeek == null) return 'Thursday';
    final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[(dayOfWeek - 1).clamp(0, 6)];
  }
}