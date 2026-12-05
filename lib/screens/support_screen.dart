import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final services = [
      _ServiceData(
        name: 'Academic Bureau',
        description: 'Academic administration, transcripts, study plans, and student records.',
        icon: Icons.school_rounded,
        color: const Color(0xFF0052D4),
        contacts: [
          _ContactData(Icons.email_outlined, 'Email', 'academic@university.ac.id'),
          _ContactData(Icons.phone_outlined, 'Phone', '+62 21 1234 5678'),
          _ContactData(Icons.access_time_outlined, 'Office Hours', 'Mon–Fri, 08:00–16:00'),
          _ContactData(Icons.location_on_outlined, 'Location', 'Admin Building, 1st Floor'),
        ],
      ),
      _ServiceData(
        name: 'Finance & Tuition',
        description: 'Tuition fees, scholarships, payment issues, and financial aid.',
        icon: Icons.account_balance_rounded,
        color: const Color(0xFF00C853),
        contacts: [
          _ContactData(Icons.email_outlined, 'Email', 'finance@university.ac.id'),
          _ContactData(Icons.phone_outlined, 'Phone', '+62 21 1234 5679'),
          _ContactData(Icons.access_time_outlined, 'Office Hours', 'Mon–Fri, 08:00–15:00'),
          _ContactData(Icons.location_on_outlined, 'Location', 'Admin Building, 2nd Floor'),
        ],
      ),
      _ServiceData(
        name: 'IT & Helpdesk',
        description: 'System issues, account access, eCampus, and technical support.',
        icon: Icons.computer_rounded,
        color: const Color(0xFF6B4EE6),
        contacts: [
          _ContactData(Icons.email_outlined, 'Email', 'helpdesk@university.ac.id'),
          _ContactData(Icons.phone_outlined, 'Phone', '+62 21 1234 5680'),
          _ContactData(Icons.access_time_outlined, 'Office Hours', 'Mon–Fri, 08:00–17:00'),
          _ContactData(Icons.location_on_outlined, 'Location', 'IT Center, Ground Floor'),
        ],
      ),
      _ServiceData(
        name: 'Student Affairs',
        description: 'Student organizations, counseling, campus life, and welfare.',
        icon: Icons.people_rounded,
        color: const Color(0xFFFF8A00),
        contacts: [
          _ContactData(Icons.email_outlined, 'Email', 'studentaffairs@university.ac.id'),
          _ContactData(Icons.phone_outlined, 'Phone', '+62 21 1234 5681'),
          _ContactData(Icons.access_time_outlined, 'Office Hours', 'Mon–Fri, 08:00–16:00'),
          _ContactData(Icons.location_on_outlined, 'Location', 'Student Center, 1st Floor'),
        ],
      ),
      _ServiceData(
        name: 'Library',
        description: 'Book loans, digital resources, study rooms, and research assistance.',
        icon: Icons.local_library_rounded,
        color: const Color(0xFF00B2FF),
        contacts: [
          _ContactData(Icons.email_outlined, 'Email', 'library@university.ac.id'),
          _ContactData(Icons.phone_outlined, 'Phone', '+62 21 1234 5682'),
          _ContactData(Icons.access_time_outlined, 'Office Hours', 'Mon–Sat, 07:00–20:00'),
          _ContactData(Icons.location_on_outlined, 'Location', 'Library Building, All Floors'),
        ],
      ),
      _ServiceData(
        name: 'Health Center',
        description: 'Medical consultations, health certificates, and campus clinic services.',
        icon: Icons.local_hospital_rounded,
        color: const Color(0xFFFF3B30),
        contacts: [
          _ContactData(Icons.email_outlined, 'Email', 'health@university.ac.id'),
          _ContactData(Icons.phone_outlined, 'Phone', '+62 21 1234 5683'),
          _ContactData(Icons.access_time_outlined, 'Office Hours', 'Mon–Fri, 08:00–16:00'),
          _ContactData(Icons.location_on_outlined, 'Location', 'Health Center Building'),
        ],
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              // ===== HEADER DENGAN FLOATING BANNER =====
              _buildHeaderWithBanner(context),
              const SizedBox(height: 55),

              // ===== LIST SERVICES =====
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: services.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) => _ServiceTile(
                    data: services[index],
                    onTap: () => _showServiceDetail(context, services[index]),
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderWithBanner(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Background Gradient Biru Electric
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(12, 48, 20, 85),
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
                'Support Center',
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

        // Floating Info Banner Putih
        Positioned(
          bottom: -40,
          left: 20,
          right: 20,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                  color: const Color(0xFF003882).withOpacity(0.12),
                )
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEBF3FF),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.help_outline_rounded, color: Color(0xFF0052D4), size: 22),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Tap a service to view contact details and office location.',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF334155),
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showServiceDetail(BuildContext context, _ServiceData data) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle Bar
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 12, bottom: 20),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Service Title Row
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: data.color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(data.icon, color: data.color, size: 26),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data.name,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        data.description,
                        style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), height: 1.3),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),
            const Text(
              'Contact Information',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 12),

            // Contact List
            ...data.contacts.map((c) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFF1F5F9)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: data.color.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(c.icon, color: data.color, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c.label,
                          style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8), fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          c.value,
                          style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A), fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }
}

// ===== SERVICE TILE =====

class _ServiceTile extends StatelessWidget {
  final _ServiceData data;
  final VoidCallback onTap;
  const _ServiceTile({required this.data, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: data.color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(data.icon, color: data.color, size: 26),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        data.description,
                        style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), height: 1.3),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFF94A3B8), size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ===== DATA MODELS =====

class _ServiceData {
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final List<_ContactData> contacts;

  _ServiceData({
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.contacts,
  });
}

class _ContactData {
  final IconData icon;
  final String label;
  final String value;
  _ContactData(this.icon, this.label, this.value);
}