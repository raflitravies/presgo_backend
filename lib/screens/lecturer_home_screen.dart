import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/schedule_model.dart';
import '../providers/auth_provider.dart';
import '../providers/chat_provider.dart';
import '../providers/home_provider.dart';
import 'lecturer_advisees_screen.dart';
import 'lecturer_announcement_screen.dart';
import 'lecturer_attendance_screen.dart';
import 'lecturer_chat_screen.dart';
import 'lecturer_courses_screen.dart';
import 'lecturer_grades_screen.dart';
import 'lecturer_schedule_screen.dart';
import 'profile_screen.dart';
import 'support_screen.dart';

class MenuItemData {
  final IconData icon;
  final String label;
  final Color color;

  MenuItemData({
    required this.icon,
    required this.label,
    required this.color,
  });
}

class LecturerHomeScreen extends StatefulWidget {
  const LecturerHomeScreen({Key? key}) : super(key: key);

  @override
  State<LecturerHomeScreen> createState() => _LecturerHomeScreenState();
}

class _LecturerHomeScreenState extends State<LecturerHomeScreen> {
  DateTime _selectedDate = DateTime.now();
  int _selectedIndex = 0;

  final List<MenuItemData> _menus = [
    MenuItemData(icon: Icons.menu_book_rounded, label: 'My Courses', color: const Color(0xFF0066FF)),
    MenuItemData(icon: Icons.fact_check_rounded, label: 'Attendance', color: const Color(0xFF00C853)),
    MenuItemData(icon: Icons.grade_rounded, label: 'Grades', color: const Color(0xFFFF8A00)),
    MenuItemData(icon: Icons.supervisor_account_rounded, label: 'Advisees', color: const Color(0xFFA100FF)),
    MenuItemData(icon: Icons.campaign_rounded, label: 'Announcement', color: const Color(0xFFFF3B30)),
    MenuItemData(icon: Icons.support_agent_rounded, label: 'Support', color: const Color(0xFF00B2FF)),
    MenuItemData(icon: Icons.chat_bubble_outline_rounded, label: 'Chat', color: const Color(0xFF6B4EE6)),
    MenuItemData(icon: Icons.more_horiz_rounded, label: 'More', color: const Color(0xFF64748B)),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<HomeProvider>(context, listen: false).loadLecturerHomeData();
      Provider.of<ChatProvider>(context, listen: false).loadRooms();
    });
  }

  void _navigateToScreen(Widget screen) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (_, __, ___) => screen,
      ),
    ).then((_) {
      if (mounted) {
        Provider.of<ChatProvider>(context, listen: false).loadRooms();
      }
    });
  }

  int _getTodayClassesCount(List<ScheduleModel> allSchedules) {
    final now = DateTime.now();
    final todayStr = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

    final todayClasses = allSchedules.where((s) {
      final isReschedule = s.type == ScheduleType.RESCHEDULE || s.type.toString().contains('RESCHEDULE');
      final isExam = s.type == ScheduleType.EXAM || s.type.toString().contains('EXAM');

      if (isReschedule) {
        return s.specificDate == todayStr;
      }

      if (isExam) {
        return s.examDate == todayStr;
      }

      if (s.dayOfWeek == now.weekday) {
        bool isCancelled = allSchedules.any((other) =>
        (other.type == ScheduleType.RESCHEDULE || other.type.toString().contains('RESCHEDULE')) &&
            other.offeringId == s.offeringId &&
            other.originalDate == todayStr);

        return !isCancelled;
      }

      return false;
    }).toList();

    return todayClasses.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTopHeaderWithCard(),
                const SizedBox(height: 95),
                _buildSectionTitle('Quick Access'),
                const SizedBox(height: 12),
                _buildMenuSection(),
                const SizedBox(height: 24),
                _buildSectionTitle('Teaching Schedule'),
                const SizedBox(height: 12),
                SizedBox(height: 78, child: _buildCalendar()),
                const SizedBox(height: 18),
                _buildScheduleSection(),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Color(0xFF0F172A),
          letterSpacing: -0.3,
        ),
      ),
    );
  }

  Widget _buildTopHeaderWithCard() {
    final authProvider = Provider.of<AuthProvider>(context);
    final homeProvider = Provider.of<HomeProvider>(context);
    final user = authProvider.user;

    final todayCount = _getTodayClassesCount(homeProvider.todaySchedule);
    final coursesCount = homeProvider.todaySchedule.map((s) => s.offeringId).toSet().length;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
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
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 115),
              child: GestureDetector(
                onTap: () => _navigateToScreen(const ProfileScreen()),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.3),
                        shape: BoxShape.circle,
                      ),
                      child: CircleAvatar(
                        radius: 26,
                        backgroundColor: Colors.white,
                        child: user?.photoUrl != null && user!.photoUrl!.isNotEmpty
                            ? ClipOval(
                          child: Image.network(
                            user.photoUrl!,
                            fit: BoxFit.cover,
                            width: 52,
                            height: 52,
                            errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.person, size: 28, color: Color(0xFF0052D4)),
                          ),
                        )
                            : const Icon(Icons.person, size: 28, color: Color(0xFF0052D4)),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.fullName ?? 'Lecturer',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: -0.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            user?.nimNip ?? '',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white.withOpacity(0.85),
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        Positioned(
          bottom: -70,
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
                _buildStatItem(
                  Icons.calendar_today_rounded,
                  todayCount.toString(),
                  "Today's Classes",
                ),
                Container(width: 1, height: 32, color: const Color(0xFFE2E8F0)),
                _buildStatItem(
                  Icons.people_alt_rounded,
                  '-',
                  'Students',
                ),
                Container(width: 1, height: 32, color: const Color(0xFFE2E8F0)),
                _buildStatItem(
                  Icons.auto_stories_rounded,
                  coursesCount.toString(),
                  'Courses',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF0052D4), size: 22),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0F172A),
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w400),
        ),
      ],
    );
  }

  Widget _buildMenuSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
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
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: _menus.sublist(0, 4).map((m) => _buildMenuItem(m)).toList(),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: _menus.sublist(4).map((m) => _buildMenuItem(m)).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(MenuItemData m) {
    return InkWell(
      onTap: () => _handleMenuTap(m.label),
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        width: 72,
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: m.color.withOpacity(0.09),
                shape: BoxShape.circle,
              ),
              child: Icon(m.icon, color: m.color, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              m.label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFF334155),
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  void _handleMenuTap(String label) {
    switch (label) {
      case 'My Courses':
        _navigateToScreen(const LecturerCoursesScreen());
        break;
      case 'Attendance':
        _navigateToScreen(const LecturerAttendanceScreen());
        break;
      case 'Grades':
        _navigateToScreen(const LecturerGradesScreen());
        break;
      case 'Advisees':
        _navigateToScreen(const LecturerAdviseesScreen());
        break;
      case 'Announcement':
        _navigateToScreen(const LecturerAnnouncementScreen());
        break;
      case 'Support':
        _navigateToScreen(const SupportScreen());
        break;
      case 'Chat':
        _navigateToScreen(const LecturerChatScreen());
        break;
    }
  }

  Widget _buildCalendar() {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final now = DateTime.now();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: PageView.builder(
        controller: PageController(initialPage: 1),
        itemCount: 3,
        itemBuilder: (context, page) {
          final offset = page - 1;
          final monday = now.subtract(Duration(days: now.weekday - 1));
          final weekStart = monday.add(Duration(days: offset * 7));
          final pageDates = List.generate(7, (i) => weekStart.add(Duration(days: i)));

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (index) {
              final currentDate = pageDates[index];

              final isSelected = currentDate.year == _selectedDate.year &&
                  currentDate.month == _selectedDate.month &&
                  currentDate.day == _selectedDate.day;

              final isToday = currentDate.year == now.year &&
                  currentDate.month == now.month &&
                  currentDate.day == now.day;

              return GestureDetector(
                onTap: () => setState(() {
                  _selectedDate = currentDate;
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 44,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF0052D4) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isToday && !isSelected ? const Color(0xFF0052D4) : Colors.transparent,
                      width: 1.5,
                    ),
                    boxShadow: isSelected
                        ? [
                      BoxShadow(
                        color: const Color(0xFF0052D4).withOpacity(0.35),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ]
                        : [
                      BoxShadow(
                        color: const Color(0xFF0F172A).withOpacity(0.02),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      )
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        days[index],
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: isSelected ? Colors.white.withOpacity(0.9) : const Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "${currentDate.day}",
                        style: TextStyle(
                          color: isSelected ? Colors.white : (isToday ? const Color(0xFF0052D4) : const Color(0xFF0F172A)),
                          fontSize: 15,
                          fontWeight: (isSelected || isToday) ? FontWeight.bold : FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          );
        },
      ),
    );
  }

  Widget _buildScheduleSection() {
    final homeProvider = Provider.of<HomeProvider>(context);
    final allSchedules = homeProvider.todaySchedule;

    final monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final formattedDate = "${_selectedDate.day} ${monthNames[_selectedDate.month - 1]}";

    final selectedDateStr = "${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}";

    final filteredSchedules = allSchedules.where((s) {
      final isReschedule = s.type == ScheduleType.RESCHEDULE || s.type.toString().contains('RESCHEDULE');
      final isExam = s.type == ScheduleType.EXAM || s.type.toString().contains('EXAM');

      if (isReschedule) {
        return s.specificDate == selectedDateStr;
      }

      if (isExam) {
        return s.examDate == selectedDateStr;
      }

      if (s.dayOfWeek == _selectedDate.weekday) {
        bool isCancelled = allSchedules.any((other) =>
        (other.type == ScheduleType.RESCHEDULE || other.type.toString().contains('RESCHEDULE')) &&
            other.offeringId == s.offeringId &&
            other.originalDate == selectedDateStr);

        return !isCancelled;
      }

      return false;
    }).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Schedule on $formattedDate",
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
              ),
              Text(
                "${filteredSchedules.length} Classes",
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0052D4)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (homeProvider.isLoading)
            const Center(child: CircularProgressIndicator())
          else if (filteredSchedules.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    blurRadius: 12,
                    offset: const Offset(0, 2),
                    color: const Color(0xFF0F172A).withOpacity(0.03),
                  )
                ],
              ),
              child: Column(
                children: const [
                  Icon(Icons.event_available_rounded, size: 40, color: Color(0xFFCBD5E1)),
                  SizedBox(height: 8),
                  Text(
                    'No teaching classes scheduled for today',
                    style: TextStyle(color: Color(0xFF64748B), fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filteredSchedules.length,
              itemBuilder: (context, index) {
                final s = filteredSchedules[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildScheduleRow(s),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildScheduleRow(ScheduleModel schedule) {
    final isReschedule = schedule.type == ScheduleType.RESCHEDULE || schedule.type.toString().contains('RESCHEDULE');
    final isExam = schedule.type == ScheduleType.EXAM || schedule.type.toString().contains('EXAM');

    final Color badgeColor;
    final Color cardBorderColor;

    if (isReschedule) {
      badgeColor = const Color(0xFFFF8A00); // Kuning / Orange
      cardBorderColor = const Color(0xFFFF8A00);
    } else if (isExam) {
      badgeColor = const Color(0xFFFF3B30); // Merah
      cardBorderColor = const Color(0xFFFF3B30);
    } else {
      badgeColor = const Color(0xFF0052D4); // Biru Utama
      cardBorderColor = const Color(0xFF0052D4);
    }

    final String displayType = isExam ? 'Exam' : (isReschedule ? 'Reschedule' : (schedule.classCode.isNotEmpty ? schedule.classCode : 'Class'));
    final String startTime = schedule.startTime.length >= 5 ? schedule.startTime.substring(0, 5) : schedule.startTime;
    final String endTime = schedule.endTime.length >= 5 ? schedule.endTime.substring(0, 5) : schedule.endTime;
    final String room = (schedule.room != null && schedule.room.toString().isNotEmpty) ? schedule.room : '-';

    return Container(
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
                      schedule.courseName,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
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
                          room,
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
              if (index == 1) {
                _navigateToScreen(const LecturerScheduleScreen());
              } else if (index == 2) {
                _navigateToScreen(const LecturerChatScreen());
              } else if (index == 3) {
                _navigateToScreen(const LecturerAnnouncementScreen());
              } else {
                setState(() => _selectedIndex = index);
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