import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/schedule_model.dart';
import '../providers/chat_provider.dart';
import '../providers/schedule_provider.dart';
import 'lecturer_announcement_screen.dart';
import 'lecturer_chat_screen.dart';
import 'lecturer_course_detail_screen.dart';
import 'lecturer_home_screen.dart';

class LecturerScheduleScreen extends StatefulWidget {
  const LecturerScheduleScreen({Key? key}) : super(key: key);

  @override
  State<LecturerScheduleScreen> createState() => _LecturerScheduleScreenState();
}

class _LecturerScheduleScreenState extends State<LecturerScheduleScreen> {
  final List<String> _days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  int _selectedIndex = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ScheduleProvider>(context, listen: false).loadLecturerSchedule();
      Provider.of<ChatProvider>(context, listen: false).loadRooms();
    });
  }

  bool _isDatePast(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return false;
    try {
      final resDate = DateTime.parse(dateStr);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final resDateOnly = DateTime(resDate.year, resDate.month, resDate.day);

      // Mengembalikan true jika tanggal reschedule sudah berlalu sebelum hari ini
      return resDateOnly.isBefore(today);
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCustomHeader(),
              Expanded(
                child: Consumer<ScheduleProvider>(
                  builder: (context, provider, _) {
                    if (provider.isLoading) {
                      return const Center(
                        child: CircularProgressIndicator(color: Color(0xFF0052D4)),
                      );
                    }

                    final schedules = provider.classSchedule;

                    if (schedules.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.calendar_today_rounded, size: 48, color: Color(0xFFCBD5E1)),
                            SizedBox(height: 12),
                            Text(
                              'No teaching schedule found',
                              style: TextStyle(color: Color(0xFF64748B), fontSize: 14, fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      );
                    }

                    // Grouping regular schedule berdasarkan dayOfWeek
                    final Map<int, List<ScheduleModel>> grouped = {};
                    final List<ScheduleModel> reschedules = [];

                    for (final s in schedules) {
                      if (s.type == ScheduleType.RESCHEDULE) {
                        // FILTER: Hanya masukkan reschedule jika tanggalnya hari ini atau yang akan datang
                        if (!_isDatePast(s.specificDate)) {
                          reschedules.add(s);
                        }
                      } else if (s.dayOfWeek != null) {
                        grouped.putIfAbsent(s.dayOfWeek!, () => []).add(s);
                      }
                    }
                    final sortedDays = grouped.keys.toList()..sort();

                    return ListView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      children: [
                        // 1. Rescheduled Teaching Sessions (Hanya yang belum lewat)
                        if (reschedules.isNotEmpty) ...[
                          const Padding(
                            padding: EdgeInsets.only(bottom: 10),
                            child: Text(
                              'Rescheduled Teaching Sessions',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFFF8A00),
                              ),
                            ),
                          ),
                          ...reschedules.map((s) => _buildLecturerClassCard(s)),
                          const SizedBox(height: 16),
                        ],

                        // 2. Jadwal Mengajar Reguler Mingguan
                        ...sortedDays.map((day) {
                          final daySchedules = grouped[day]!;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                margin: const EdgeInsets.only(bottom: 10, top: 6),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE2E8F0),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  _days[(day - 1).clamp(0, 6)],
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF475569),
                                  ),
                                ),
                              ),
                              ...daySchedules.map((s) => _buildLecturerClassCard(s)),
                              const SizedBox(height: 14),
                            ],
                          );
                        }),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildCustomHeader() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Text(
        'Teaching Schedule',
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Color(0xFF0F172A),
          letterSpacing: -0.4,
        ),
      ),
    );
  }

  Widget _buildLecturerClassCard(ScheduleModel s) {
    final start = s.startTime.length >= 5 ? s.startTime.substring(0, 5) : s.startTime;
    final end = s.endTime.length >= 5 ? s.endTime.substring(0, 5) : s.endTime;

    final typeStr = s.type.name;
    final isPracticum = typeStr.toLowerCase().contains('practicum');
    final isReschedule = s.type == ScheduleType.RESCHEDULE;

    // Skema Warna Konsisten
    Color badgeColor = const Color(0xFF0052D4);
    Color cardBorderColor = const Color(0xFF0052D4);
    String typeLabel = typeStr.toUpperCase();

    if (isPracticum) {
      badgeColor = const Color(0xFF00B2FF);
      cardBorderColor = const Color(0xFF00B2FF);
      typeLabel = 'PRACTICUM';
    } else if (isReschedule) {
      badgeColor = const Color(0xFFFF8A00);
      cardBorderColor = const Color(0xFFFF8A00);
      typeLabel = 'RESCHEDULE';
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
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            Navigator.push(
              context,
              PageRouteBuilder(
                transitionDuration: Duration.zero,
                reverseTransitionDuration: Duration.zero,
                pageBuilder: (_, __, ___) => LecturerCourseDetailScreen(schedule: s),
              ),
            );
          },
          child: IntrinsicHeight(
            child: Row(
              children: [
                // Aksen Garis Kiri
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
                // Bagian Jam
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(start, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                      Text(end, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: Color(0xFF64748B))),
                    ],
                  ),
                ),
                Container(width: 1, height: 40, color: const Color(0xFFF1F5F9)),
                // Detail Matakuliah
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.courseName,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (isReschedule && s.specificDate != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            'Date: ${s.specificDate}',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFFFF8A00)),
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
                                typeLabel,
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
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    final icons = [
      Icons.home_rounded,
      Icons.calendar_month_rounded,
      Icons.chat_bubble_outline_rounded,
      Icons.campaign_rounded
    ];

    return Container(
      height: 68,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          )
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(icons.length, (index) {
          final selected = _selectedIndex == index;
          return InkWell(
            onTap: () {
              if (index == 0) {
                Navigator.pushAndRemoveUntil(
                  context,
                  PageRouteBuilder(
                    transitionDuration: Duration.zero,
                    reverseTransitionDuration: Duration.zero,
                    pageBuilder: (_, __, ___) => const LecturerHomeScreen(),
                  ),
                      (route) => false,
                );
              } else if (index == 1) {
                setState(() => _selectedIndex = 1);
              } else if (index == 2) {
                Navigator.pushReplacement(
                  context,
                  PageRouteBuilder(
                    transitionDuration: Duration.zero,
                    reverseTransitionDuration: Duration.zero,
                    pageBuilder: (_, __, ___) => const LecturerChatScreen(),
                  ),
                );
              } else if (index == 3) {
                Navigator.pushReplacement(
                  context,
                  PageRouteBuilder(
                    transitionDuration: Duration.zero,
                    reverseTransitionDuration: Duration.zero,
                    pageBuilder: (_, __, ___) => const LecturerAnnouncementScreen(),
                  ),
                );
              }
            },
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: selected
                  ? BoxDecoration(
                color: const Color(0xFFEBF3FF),
                borderRadius: BorderRadius.circular(16),
              )
                  : null,
              child: index == 2
                  ? _buildChatNavIcon(icons[index], selected)
                  : Icon(
                      icons[index],
                      color: selected ? const Color(0xFF0052D4) : const Color(0xFF94A3B8),
                      size: 24,
                    ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildChatNavIcon(IconData icon, bool selected) {
    return Consumer<ChatProvider>(
      builder: (context, chatProvider, _) {
        final totalUnread = chatProvider.rooms.fold<int>(
          0,
          (sum, room) => sum + room.unreadCount,
        );

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(
              icon,
              color: selected ? const Color(0xFF0052D4) : const Color(0xFF94A3B8),
              size: 24,
            ),
            if (totalUnread > 0)
              Positioned(
                right: -6,
                top: -5,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                  constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: Center(
                    child: Text(
                      totalUnread > 99 ? '99+' : '$totalUnread',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        height: 1.1,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}