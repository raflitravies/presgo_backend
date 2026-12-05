import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/attendance_provider.dart';
import '../models/attendance_model.dart';

class PresenceScreen extends StatefulWidget {
  const PresenceScreen({Key? key}) : super(key: key);

  @override
  State<PresenceScreen> createState() => _PresenceScreenState();
}

class _PresenceScreenState extends State<PresenceScreen> {
  final Color _bgColor = const Color(0xFFF4F7FA);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AttendanceProvider>(context, listen: false).loadMySummary();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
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
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Presence',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Consumer<AttendanceProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFF0052D4)),
              );
            }

            if (provider.summary.isEmpty) {
              return const Center(
                child: Text(
                  'No enrolled courses found',
                  style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                ),
              );
            }

            return ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(20),
              itemCount: provider.summary.length,
              itemBuilder: (context, index) {
                final s = provider.summary[index];
                return _buildCourseCard(s);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildCourseCard(AttendanceSummaryModel s) {
    final percentageInt = s.attendancePercentage.toInt();
    final progressColor = _getProgressColor(s.attendancePercentage);

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        PageRouteBuilder(
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (_, __, ___) => CoursePresenceDetailScreen(summary: s),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              blurRadius: 16,
              color: const Color(0xFF0F172A).withOpacity(0.04),
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Circular Progress Indicator Ring
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 48,
                      height: 48,
                      child: CircularProgressIndicator(
                        value: s.totalSessions > 0
                            ? (s.totalPresent / s.totalSessions).clamp(0.0, 1.0)
                            : 0,
                        strokeWidth: 4.5,
                        backgroundColor: const Color(0xFFE2E8F0),
                        color: progressColor,
                      ),
                    ),
                    Text(
                      '$percentageInt%',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: progressColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.courseName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                          letterSpacing: -0.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${s.courseCode} • Class ${s.classCode}',
                        style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w400),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFF94A3B8), size: 16),
              ],
            ),
            const SizedBox(height: 16),
            Container(height: 1, color: const Color(0xFFF1F5F9)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem('${s.totalPresent}', 'Present', const Color(0xFF00C853)),
                _buildStatItem('${s.totalAbsent}', 'Absent', const Color(0xFFFF3B30)),
                _buildStatItem('${s.totalSick}', 'Sick', const Color(0xFFFF8A00)),
                _buildStatItem('${s.totalExcused}', 'Permit', const Color(0xFF0052D4)),
                _buildStatItem('${s.totalSessions}', 'Total', const Color(0xFF64748B)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String value, String label, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8), fontWeight: FontWeight.w500)),
      ],
    );
  }

  Color _getProgressColor(double percentage) {
    if (percentage >= 80) return const Color(0xFF00C853);
    if (percentage >= 60) return const Color(0xFFFF8A00);
    return const Color(0xFFFF3B30);
  }
}

// ===================================================================
// DETAIL SCREEN (REACTIVE REAL-TIME UPDATE)
// ===================================================================

class CoursePresenceDetailScreen extends StatefulWidget {
  final AttendanceSummaryModel summary;
  const CoursePresenceDetailScreen({Key? key, required this.summary}) : super(key: key);

  @override
  State<CoursePresenceDetailScreen> createState() => _CoursePresenceDetailScreenState();
}

class _CoursePresenceDetailScreenState extends State<CoursePresenceDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<AttendanceProvider>(context, listen: false);
      provider.loadMyRecordsByOffering(widget.summary.offeringId);
      provider.loadMySummary();
    });
  }

  void _showCheckInDialog() async {
    final pinController = TextEditingController();
    final provider = Provider.of<AttendanceProvider>(context, listen: false);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator(color: Color(0xFF0052D4))),
    );

    final activeSessions = await provider.getActiveSessionsByOffering(widget.summary.offeringId);

    if (!mounted) return;
    Navigator.pop(context);

    AttendanceSessionModel? selectedSession = activeSessions.isNotEmpty ? activeSessions.first : null;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            widget.summary.courseName,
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
                      await prov.loadMyRecordsByOffering(widget.summary.offeringId);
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
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Consumer<AttendanceProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator(color: Color(0xFF0052D4)));
            }

            final currentSummary = provider.summary.firstWhere(
                  (s) => s.offeringId == widget.summary.offeringId,
              orElse: () => widget.summary,
            );

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  // Floating Header Card
                  _buildHeaderWithFloatingCard(currentSummary),
                  const SizedBox(height: 75),
                  // Records List
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: provider.records.isEmpty
                        ? Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 36),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Center(
                        child: Text(
                          'No attendance records found',
                          style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                        ),
                      ),
                    )
                        : Column(
                      children: provider.records.map((r) => _buildRecordItem(r)).toList(),
                    ),
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCheckInDialog,
        backgroundColor: const Color(0xFF0052D4),
        elevation: 4,
        icon: const Icon(Icons.fingerprint_rounded, color: Colors.white),
        label: const Text('Check In', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildHeaderWithFloatingCard(AttendanceSummaryModel summary) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Electric Blue Header Background
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(12, 48, 20, 100),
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      summary.courseName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        letterSpacing: -0.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${summary.courseCode} • Class ${summary.classCode}',
                      style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Floating Summary Card
        Positioned(
          bottom: -60,
          left: 20,
          right: 20,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                  color: const Color(0xFF003882).withOpacity(0.12),
                )
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryItem('${summary.totalSessions}', 'Sessions', Icons.calendar_today_rounded),
                Container(width: 1, height: 28, color: const Color(0xFFE2E8F0)),
                _buildSummaryItem('${summary.totalPresent}', 'Present', Icons.check_circle_rounded),
                Container(width: 1, height: 28, color: const Color(0xFFE2E8F0)),
                _buildSummaryItem('${summary.totalAbsent}', 'Absent', Icons.cancel_rounded),
                Container(width: 1, height: 28, color: const Color(0xFFE2E8F0)),
                _buildSummaryItem('${summary.attendancePercentage.toStringAsFixed(0)}%', 'Rate', Icons.percent_rounded),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryItem(String value, String label, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF0052D4), size: 20),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
        Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w500)),
      ],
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
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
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
}