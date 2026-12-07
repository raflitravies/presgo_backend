import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/schedule_model.dart';
import '../providers/auth_provider.dart';
import '../providers/chat_provider.dart';
import '../providers/home_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/network/api_client.dart';
import 'advisor_screen.dart';
import 'announcement_screen.dart';
import 'assignment_screen.dart';
import 'chat_screen.dart';
import 'course_detail_screen.dart';
import 'evaluation_screen.dart';
import 'event_screen.dart';
import 'library_screen.dart';
import 'presence_screen.dart';
import 'profile_screen.dart';
import 'schedule_screen.dart';
import 'support_screen.dart';
import 'transcript_screen.dart';
import 'tuition_screen.dart';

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

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  DateTime _selectedDate = DateTime.now();

  static final List<MenuItemData> _defaultAllMenus = [
    MenuItemData(icon: Icons.check_circle_outline_rounded, label: 'Presence', color: const Color(0xFF0066FF)),
    MenuItemData(icon: Icons.event_note_rounded, label: 'Events', color: const Color(0xFF6B4EE6)),
    MenuItemData(icon: Icons.hourglass_empty_rounded, label: 'Advisor', color: const Color(0xFFFF8A00)),
    MenuItemData(icon: Icons.star_rate_rounded, label: 'Evaluation', color: const Color(0xFFFFB800)),
    MenuItemData(icon: Icons.support_agent_rounded, label: 'Support', color: const Color(0xFF00B2FF)),
    MenuItemData(icon: Icons.receipt_long_rounded, label: 'Tuition', color: const Color(0xFFA100FF)),
    MenuItemData(icon: Icons.assignment_rounded, label: 'Assignment', color: const Color(0xFF00C853)),
    MenuItemData(icon: Icons.school_rounded, label: 'eCampus', color: const Color(0xFFFF5252)),
    MenuItemData(icon: Icons.local_library_rounded, label: 'Library', color: const Color(0xFF0066FF)),
  ];

  late List<MenuItemData> _favouriteMenus = _defaultAllMenus.sublist(0, 7);
  late List<MenuItemData> _moreMenus = _defaultAllMenus.sublist(7);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final homeProvider = Provider.of<HomeProvider>(context, listen: false);
      _loadSavedMenuLayout(authProvider.user?.id);
      if (authProvider.isStudent) {
        homeProvider.loadHomeData();
      } else if (authProvider.isLecturer) {
        homeProvider.loadLecturerHomeData();
      }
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

  void _applySerializedLayout(String raw) {
    final parts = raw.split('|');
    final favLabels = parts[0].split(',').where((e) => e.isNotEmpty).toList();
    final moreLabels = parts.length > 1
        ? parts[1].split(',').where((e) => e.isNotEmpty).toList()
        : <String>[];

    final menuMap = {for (final m in _defaultAllMenus) m.label: m};
    final loadedFavs = favLabels.where(menuMap.containsKey).map((l) => menuMap[l]!).toList();
    final loadedMores = moreLabels.where(menuMap.containsKey).map((l) => menuMap[l]!).toList();

    final used = {...loadedFavs.map((m) => m.label), ...loadedMores.map((m) => m.label)};
    for (final m in _defaultAllMenus) {
      if (!used.contains(m.label)) loadedMores.add(m);
    }

    if (loadedFavs.isNotEmpty && mounted) {
      setState(() {
        _favouriteMenus = loadedFavs;
        _moreMenus = loadedMores;
      });
    }
  }

  Future<void> _loadSavedMenuLayout(int? userId) async {
    if (userId == null) return;
    final prefs = await SharedPreferences.getInstance();
    final key = 'menu_layout_$userId';

    // 1. Muat instan dari cache lokal per userId
    final cached = prefs.getString(key);
    if (cached != null && cached.isNotEmpty) {
      _applySerializedLayout(cached);
    }

    // 2. Sinkronkan dari database backend (agar permanen lintas device/browser)
    try {
      final res = await ApiClient().get('/users/me');
      final remote = res['data']?['favouriteMenus'] as String?;
      if (remote != null && remote.isNotEmpty) {
        await prefs.setString(key, remote);
        _applySerializedLayout(remote);
      }
    } catch (_) {}
  }

  Future<void> _saveMenuLayout(List<MenuItemData> favs, List<MenuItemData> mores) async {
    final userId = Provider.of<AuthProvider>(context, listen: false).user?.id;
    if (userId == null) return;

    final serialized =
        '${favs.map((m) => m.label).join(',')}|${mores.map((m) => m.label).join(',')}';

    // 1. Simpan permanen di local storage per userId
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('menu_layout_$userId', serialized);

    // 2. Simpan ke database backend
    try {
      await ApiClient().put('/users/me/menu-layout', {
        'favouriteMenus': serialized,
      });
    } catch (_) {}
  }

  void _openAllMenus() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AllMenusSheet(
        favouriteMenus: List.from(_favouriteMenus),
        moreMenus: List.from(_moreMenus),
        onSave: (favs, mores) {
          setState(() {
            _favouriteMenus = favs;
            _moreMenus = mores;
          });
          _saveMenuLayout(favs, mores);
        },
      ),
    );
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
                _buildSectionTitle('Class Schedule'),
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
    final transcript = homeProvider.transcript;
    final isStudent = authProvider.isStudent;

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
                            user?.fullName ?? 'Loading...',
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
          child: isStudent
              ? GestureDetector(
            onTap: () => _navigateToScreen(const TranscriptScreen()),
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
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Cumulative GPA",
                            style: TextStyle(color: Color(0xFF64748B), fontSize: 12, fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 4),
                          homeProvider.isLoading
                              ? const SizedBox(
                            height: 28,
                            width: 28,
                            child: CircularProgressIndicator(color: Color(0xFF0052D4), strokeWidth: 2),
                          )
                              : Text(
                            transcript != null ? transcript.cumulativeGpa.toStringAsFixed(2) : '0.00',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0F172A),
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEBF3FF),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.stars_rounded, color: Color(0xFF0052D4), size: 28),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(height: 1, color: const Color(0xFFF1F5F9)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildCardStatItem(
                        "Credits Earned",
                        transcript != null ? '${transcript.totalCredits} SKS' : '0 SKS',
                      ),
                      Container(width: 1, height: 22, color: const Color(0xFFE2E8F0)),
                      _buildCardStatItem(
                        "Active Semester",
                        transcript != null ? 'Semester ${transcript.semesters.length}' : '-',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          )
              : Container(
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
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEBF3FF),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.calendar_today_rounded, color: Color(0xFF0052D4), size: 24),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Today's Teaching Schedule",
                      style: TextStyle(color: Color(0xFF64748B), fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 4),
                    homeProvider.isLoading
                        ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(color: Color(0xFF0052D4), strokeWidth: 2),
                    )
                        : Text(
                      '${homeProvider.todaySchedule.length} class(es) today',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCardStatItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w400)),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
        ),
      ],
    );
  }

  Widget _buildMenuSection() {
    final displayed = _favouriteMenus.take(7).toList();
    final allItems = [...displayed, MenuItemData(icon: Icons.more_horiz_rounded, label: 'More', color: const Color(0xFF64748B))];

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
              children: allItems.sublist(0, 4).map((m) => _buildMenuItem(m, onTap: _menuTap(m.label))).toList(),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: allItems.sublist(4).map((m) => _buildMenuItem(m, onTap: _menuTap(m.label))).toList(),
            ),
          ],
        ),
      ),
    );
  }

  VoidCallback _menuTap(String label) {
    switch (label) {
      case 'Presence':
        return () => _navigateToScreen(const PresenceScreen());
      case 'Events':
        return () => _navigateToScreen(const EventScreen());
      case 'Advisor':
        return () => _navigateToScreen(const AdvisorScreen());
      case 'Evaluation':
        return () => _navigateToScreen(const EvaluationScreen());
      case 'Support':
        return () => _navigateToScreen(const SupportScreen());
      case 'Tuition':
        return () => _navigateToScreen(const TuitionScreen());
      case 'Assignment':
        return () => _navigateToScreen(const AssignmentScreen());
      case 'Library':
        return () => _navigateToScreen(const LibraryScreen());
      case 'More':
        return _openAllMenus;
      default:
        return () {};
    }
  }

  Widget _buildMenuItem(MenuItemData m, {required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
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

  // DISESUAIKAN DENGAN LOGIKA PRESISE LECTURER HOME SCREEN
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
                    'No classes scheduled for today',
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
      badgeColor = const Color(0xFFFF8A00);
      cardBorderColor = const Color(0xFFFF8A00);
    } else if (isExam) {
      badgeColor = const Color(0xFFFF3B30);
      cardBorderColor = const Color(0xFFFF3B30);
    } else {
      badgeColor = const Color(0xFF0052D4);
      cardBorderColor = const Color(0xFF0052D4);
    }

    final String displayType = isExam ? 'Exam' : (isReschedule ? 'Reschedule' : (schedule.classCode.isNotEmpty ? schedule.classCode : 'Class'));
    final String startTime = schedule.startTime.length >= 5 ? schedule.startTime.substring(0, 5) : schedule.startTime;
    final String endTime = schedule.endTime.length >= 5 ? schedule.endTime.substring(0, 5) : schedule.endTime;
    final String room = schedule.room.isNotEmpty ? schedule.room : '-';

    final isClickable = !isReschedule && !isExam;

    final cardChild = Container(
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

    if (isClickable) {
      return GestureDetector(
        onTap: () => _navigateToScreen(CourseDetailScreen(schedule: schedule)),
        child: cardChild,
      );
    }

    return cardChild;
  }

  Widget _buildBottomNav() {
    final icons = [
      Icons.home_rounded,
      Icons.calendar_month_rounded,
      Icons.qr_code_scanner_rounded,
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
                _navigateToScreen(const ScheduleScreen());
              } else if (index == 3) {
                _navigateToScreen(const ChatScreen());
              } else if (index == 4) {
                _navigateToScreen(const AnnouncementScreen());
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
              child: index == 3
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

class _AllMenusSheet extends StatefulWidget {
  final List<MenuItemData> favouriteMenus;
  final List<MenuItemData> moreMenus;
  final void Function(List<MenuItemData> favs, List<MenuItemData> mores) onSave;

  const _AllMenusSheet({
    required this.favouriteMenus,
    required this.moreMenus,
    required this.onSave,
  });

  @override
  State<_AllMenusSheet> createState() => _AllMenusSheetState();
}

class _AllMenusSheetState extends State<_AllMenusSheet> {
  bool _isEditing = false;
  late List<MenuItemData> _favs;
  late List<MenuItemData> _mores;

  String? _hovering;
  int _hoverIndex = -1;

  @override
  void initState() {
    super.initState();
    _favs = List.from(widget.favouriteMenus);
    _mores = List.from(widget.moreMenus);
  }

  void _onSave() {
    setState(() => _isEditing = false);
    widget.onSave(_favs, _mores);
  }

  void _navigateToScreen(Widget screen) {
    Navigator.pop(context);
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (_, __, ___) => screen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 4),
            width: 36,
            height: 4,
            decoration: BoxDecoration(color: const Color(0xFFE2E8F0), borderRadius: BorderRadius.circular(2)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(width: 32),
                const Text('All Menus', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(color: Color(0xFFF1F5F9), shape: BoxShape.circle),
                    child: const Icon(Icons.close_rounded, size: 18, color: Color(0xFF64748B)),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Favourite', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                      GestureDetector(
                        onTap: () => _isEditing ? _onSave() : setState(() => _isEditing = true),
                        child: Text(
                          _isEditing ? 'Done' : 'Edit',
                          style: const TextStyle(fontSize: 14, color: Color(0xFF0052D4), fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildDragGrid(_favs, 'fav'),
                  const SizedBox(height: 24),
                  const Text('More', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                  const SizedBox(height: 16),
                  _buildDragGrid(_mores, 'more'),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDragGrid(List<MenuItemData> items, String section) {
    final screenWidth = MediaQuery.of(context).size.width - 40;
    final itemWidth = screenWidth / 4;

    return Wrap(
      spacing: 0,
      runSpacing: 16,
      children: List.generate(items.length, (index) {
        final item = items[index];
        final isHoverTarget = _hovering == section && _hoverIndex == index;
        final menuWidget = _menuItemWidget(item, editing: _isEditing, highlighted: isHoverTarget);

        if (!_isEditing) {
          return GestureDetector(
            onTap: () {
              switch (item.label) {
                case 'Presence':
                  _navigateToScreen(const PresenceScreen());
                  break;
                case 'Events':
                  _navigateToScreen(const EventScreen());
                  break;
                case 'Support':
                  _navigateToScreen(const SupportScreen());
                  break;
                case 'Tuition':
                  _navigateToScreen(const TuitionScreen());
                  break;
                case 'Assignment':
                  _navigateToScreen(const AssignmentScreen());
                  break;
                case 'Library':
                  _navigateToScreen(const LibraryScreen());
                  break;
                case 'Evaluation':
                  _navigateToScreen(const EvaluationScreen());
                  break;
                case 'Advisor':
                  _navigateToScreen(const AdvisorScreen());
                  break;
              }
            },
            child: SizedBox(width: itemWidth, child: menuWidget),
          );
        }

        return SizedBox(
          width: itemWidth,
          child: DragTarget<Map<String, dynamic>>(
            onWillAcceptWithDetails: (details) {
              final data = details.data;
              if (data['from'] == section && data['fromIndex'] == index) return false;
              setState(() {
                _hovering = section;
                _hoverIndex = index;
              });
              return true;
            },
            onLeave: (_) => setState(() {
              _hovering = null;
              _hoverIndex = -1;
            }),
            onAcceptWithDetails: (details) {
              final data = details.data;
              final fromSection = data['from'] as String;
              final fromIndex = data['fromIndex'] as int;
              final draggedItem = data['item'] as MenuItemData;

              setState(() {
                if (fromSection == section) {
                  final list = section == 'fav' ? _favs : _mores;
                  final temp = list[index];
                  list[index] = draggedItem;
                  list[fromIndex] = temp;
                } else {
                  final fromList = fromSection == 'fav' ? _favs : _mores;
                  final toList = section == 'fav' ? _favs : _mores;
                  final targetItem = toList[index];
                  toList[index] = draggedItem;
                  fromList[fromIndex] = targetItem;
                }
                _hovering = null;
                _hoverIndex = -1;
              });
            },
            builder: (context, candidateData, rejectedData) {
              final highlight = candidateData.isNotEmpty;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                decoration: highlight
                    ? BoxDecoration(
                  color: const Color(0xFF0052D4).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                )
                    : null,
                child: Draggable<Map<String, dynamic>>(
                  data: {'item': item, 'from': section, 'fromIndex': index},
                  onDragStarted: () => setState(() {
                    _hovering = section;
                  }),
                  onDragEnd: (_) => setState(() {
                    _hovering = null;
                    _hoverIndex = -1;
                  }),
                  feedback: Material(
                    color: Colors.transparent,
                    child: SizedBox(
                      width: itemWidth,
                      child: Transform.scale(
                        scale: 1.1,
                        child: _menuItemWidget(item, editing: false, highlighted: false),
                      ),
                    ),
                  ),
                  childWhenDragging: Opacity(
                    opacity: 0.25,
                    child: _menuItemWidget(item, editing: true, highlighted: false),
                  ),
                  child: _menuItemWidget(item, editing: true, highlighted: highlight),
                ),
              );
            },
          ),
        );
      }),
    );
  }

  Widget _menuItemWidget(MenuItemData m, {required bool editing, required bool highlighted}) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.topRight,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: editing ? const Color(0xFFEBF3FF) : m.color.withOpacity(0.09),
                border: editing
                    ? Border.all(
                  color: const Color(0xFF0052D4),
                  width: 1.5,
                )
                    : null,
              ),
              child: Icon(m.icon, color: m.color, size: 24),
            ),
            if (editing)
              Container(
                width: 16,
                height: 16,
                decoration: const BoxDecoration(color: Color(0xFF64748B), shape: BoxShape.circle),
                child: const Icon(Icons.drag_handle_rounded, size: 10, color: Colors.white),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          m.label,
          style: const TextStyle(fontSize: 11, color: Color(0xFF334155), fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}