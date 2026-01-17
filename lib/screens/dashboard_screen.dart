import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart' as intl;
import 'dart:math' as math;
import 'dart:ui'; 
import './localization_helper.dart'; 
import '../models/user_model.dart';
import '../utils/commit_tracker.dart';

// Import other pages
import 'doctors_list_page.dart';
import 'patients_list_page.dart';
import 'appointment_page.dart';
import 'admin_panel_page.dart';
import 'employee_list_page.dart';
import 'labs_page.dart';
import 'Surgeries.dart';
import 'pharmacy.dart';
import 'icu_page.dart';
import 'settings_page.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with TickerProviderStateMixin {
  final User? currentUser = FirebaseAuth.instance.currentUser;
  
  late AnimationController _bubbleController;
  final List<Bubble> bubbles = [];
  final int numberOfBubbles = 15;

  // Commit tracker for dashboard changes
  final CommitTracker _commitTracker = CommitTracker();

  @override
  void initState() {
    super.initState();
    _bubbleController = AnimationController(
      duration: const Duration(seconds: 5),
      vsync: this,
    )..repeat();

    _bubbleController.addListener(() {
      setState(() {
        for (var bubble in bubbles) {
          bubble.y -= bubble.speed;
          if (bubble.y < -100) {
            bubble.y = MediaQuery.of(context).size.height + 50;
            bubble.x = math.Random().nextDouble() * MediaQuery.of(context).size.width;
          }
        }
      });
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initBubbles();
    });
  }

  void _initBubbles() {
    final size = MediaQuery.of(context).size;
    final random = math.Random();
    // Bubble colors
    final List<Color> bubbleColors = [
      Colors.blue.shade100, Colors.cyan.shade100, Colors.purple.shade100
    ];

    for (int i = 0; i < numberOfBubbles; i++) {
      bubbles.add(Bubble(
        x: random.nextDouble() * size.width,
        y: random.nextDouble() * size.height,
        size: random.nextDouble() * 80 + 20,
        speed: random.nextDouble() * 2 + 0.5,
        color: bubbleColors[random.nextInt(bubbleColors.length)],
      ));
    }
  }

  @override
  void dispose() {
    _bubbleController.dispose();
    super.dispose();
  }

  // Get user role from Firestore
  Future<String> _getUserRole() async {
    try {
      if (currentUser == null) return 'employ';
      
      var userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser!.uid)
          .get();
      
      if (userDoc.exists) {
        UserModel user = UserModel.fromMap(userDoc.data()!);
        return user.role ?? 'employ';
      }
    } catch (e) {
      print('Error fetching user role: $e');
    }
    return 'employ';
  }

  @override
  Widget build(BuildContext context) {
    // Determine colors based on current mode (dark or light)
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color textColor = isDark ? Colors.white : const Color(0xFF1E293B);
    final Color cardColor = isDark ? const Color(0xFF1F2937) : Colors.white;
    final Color primarySoft = const Color(0xFF3B82F6);

    // Date based on device language
    String localeCode = Localizations.localeOf(context).languageCode;
    String dateToday = intl.DateFormat('EEEE, d MMMM', localeCode).format(DateTime.now());

    return FutureBuilder<String>(
      future: _getUserRole(),
      builder: (context, snapshot) {
        final userRole = snapshot.data ?? 'employ';
        
        // Record the role-based dashboard access
        _commitTracker.recordCommit(
          fileName: 'dashboard_screen.dart',
          description: 'Dashboard loaded with role-based access',
          commitType: CommitType.feat,
          solution: 'User role: $userRole',
        );

        // Get available services based on role
        final availableServices = _getServicesForRole(userRole);

        return Scaffold(
          body: Stack(
            children: [
              // 1. Bubbles (only in light mode to reduce distraction in dark mode)
              if (!isDark) ...bubbles.map((b) => Positioned(
                top: b.y,
                left: b.x,
                child: Container(
                  width: b.size,
                  height: b.size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: b.color.withOpacity(0.5),
                  ),
                ),
              )),

              // 2. Blur effect (stronger in dark mode)
              BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
                child: Container(color: (isDark ? Colors.black : Colors.white).withOpacity(0.3)),
              ),

              // 3. Content
              SafeArea(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        _buildCleanHeader(dateToday, textColor, primarySoft, userRole),
                        const SizedBox(height: 30),
                        _buildSummaryCard(cardColor, textColor, primarySoft, userRole),
                        const SizedBox(height: 30),
                        _buildServicesHeader(textColor),
                        const SizedBox(height: 20),
                        _buildBentoGrid(cardColor, textColor, availableServices, userRole),
                        const SizedBox(height: 50),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Get services available for specific role
  List<DashboardService> _getServicesForRole(String role) {
    final allServices = [
      // Patients - Available to all roles
      DashboardService(
        title: T.t(context, 'patients'),
        icon: Icons.people_outline_rounded,
        color: Colors.blue,
        page: const PatientsListPage(),
        roles: ['admin', 'doctor', 'employ'],
      ),
      
      // Doctors - Admin and Doctor only
      DashboardService(
        title: T.t(context, 'doctors'),
        icon: Icons.medical_services_outlined,
        color: Colors.teal,
        page: const DoctorsListPage(),
        roles: ['admin', 'doctor'],
      ),
      
      // Appointments - Available to all
      DashboardService(
        title: T.t(context, 'appointments'),
        icon: Icons.calendar_today_rounded,
        color: Colors.orange,
        page: const AppointmentPage(),
        roles: ['admin', 'doctor', 'employ'],
      ),
      
      // Pharmacy - Admin and Doctor only
      DashboardService(
        title: T.t(context, 'pharmacy'),
        icon: Icons.local_pharmacy_outlined,
        color: Colors.pink,
        page: const PharmacyPage(),
        roles: ['admin', 'doctor'],
      ),
      
      // Emergency/ICU - Admin and Doctor only
      DashboardService(
        title: T.t(context, 'emergency'),
        icon: Icons.monitor_heart_outlined,
        color: Colors.red,
        page: const ICUPage(),
        roles: ['admin', 'doctor'],
      ),
      
      // HR/Admin Panel - Admin only
      DashboardService(
        title: T.t(context, 'hr'),
        subtitle: T.t(context, 'hr_subtitle'),
        icon: Icons.admin_panel_settings_outlined,
        color: Colors.indigo,
        page: const AdminPanelPage(),
        roles: ['admin'],
        isWide: true,
      ),
      
      // Labs - Admin and Doctor only
      DashboardService(
        title: T.t(context, 'lab'),
        icon: Icons.science_outlined,
        color: Colors.purple,
        page: const LabsPage(),
        roles: ['admin', 'doctor'],
      ),
      
      // Surgery - Admin and Doctor only
      DashboardService(
        title: T.t(context, 'surgery'),
        icon: Icons.content_cut_outlined,
        color: Colors.cyan,
        page: const SurgeriesPage(),
        roles: ['admin', 'doctor'],
      ),
    ];

    // Filter services based on role
    return allServices.where((service) {
      return service.roles.contains(role);
    }).toList();
  }

  // --- Header ---
  Widget _buildCleanHeader(String date, Color textColor, Color primaryColor, String userRole) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              date,
              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
                fontFamily: 'Tajawal',
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  T.t(context, 'hello'),
                  style: TextStyle(color: textColor, fontSize: 26, fontFamily: 'Tajawal'),
                ),
                const SizedBox(width: 8),
                // Show role badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getRoleColor(userRole),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _getRoleDisplayName(userRole),
                    style: const TextStyle(color: Colors.white, fontSize: 14, fontFamily: 'Tajawal'),
                  ),
                ),
              ],
            ),
          ],
        ),
        // Settings button
        GestureDetector(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsPage())),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Colors.black12, blurRadius: 10, offset: const Offset(0, 5)),
              ],
            ),
            child: Icon(Icons.settings_rounded, color: Colors.grey, size: 28),
          ),
        ),
      ],
    );
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'admin': return Colors.red;
      case 'doctor': return Colors.blue;
      case 'employ': return Colors.green;
      default: return Colors.grey;
    }
  }

  String _getRoleDisplayName(String role) {
    switch (role) {
      case 'admin': return 'مدير';
      case 'doctor': return 'طبيب';
      case 'employ': return 'موظف';
      default: return 'موظف';
    }
  }

  Widget _buildServicesHeader(Color textColor) {
    return Row(
      children: [
        Text(
          T.t(context, 'quick_services'),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: textColor,
            fontFamily: 'Tajawal',
          ),
        ),
      ],
    );
  }

  // --- Summary Card ---
  Widget _buildSummaryCard(Color bg, Color txt, Color primary, String userRole) {
    // Customize card content based on role
    String title = userRole == 'employ' ? 'المواعيد الجديدة' : 'المرضى الحاليين';
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(color: primary.withOpacity(0.1), blurRadius: 40, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(width: 8, height: 8, decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.green)),
                      const SizedBox(width: 8),
                      Text(T.t(context, 'general_status'), style: TextStyle(color: Colors.grey, fontSize: 14, fontFamily: 'Tajawal')),
                    ],
                  ),
                  const SizedBox(height: 10),
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance.collection('patients').snapshots(),
                    builder: (context, snapshot) {
                      String count = snapshot.hasData ? snapshot.data!.docs.length.toString() : "...";
                      return Text("$count $title",
                          style: TextStyle(color: txt, fontSize: 32, fontWeight: FontWeight.bold, fontFamily: 'Tajawal'));
                    },
                  ),
                ],
              ),
              Icon(Icons.bar_chart_rounded, color: primary, size: 40),
            ],
          ),
          const SizedBox(height: 25),
          Text(T.t(context, 'bed_occupancy'), style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 8),
          Container(
            height: 8,
            width: double.infinity,
            decoration: BoxDecoration(color: Colors.grey.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: 0.7,
              child: Container(
                decoration: BoxDecoration(
                  color: primary,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Bento Grid with Role-Based Filtering ---
  Widget _buildBentoGrid(Color cardBg, Color txtColor, List<DashboardService> services, String userRole) {
    return Column(
      children: [
        // Build rows based on available services
        ..._buildServiceRows(services, cardBg, txtColor),
      ],
    );
  }

  List<Widget> _buildServiceRows(List<DashboardService> services, Color cardBg, Color txtColor) {
    final rows = <Widget>[];
    var currentRow = <DashboardService>[];
    
    for (var service in services) {
      if (service.isWide) {
        // If we have items in current row, add them first
        if (currentRow.isNotEmpty) {
          rows.add(_buildRow(currentRow, cardBg, txtColor));
          currentRow = [];
        }
        // Add wide card as full width
        rows.add(_buildWideCard(service, cardBg, txtColor));
      } else {
        currentRow.add(service);
        if (currentRow.length == 2) {
          rows.add(_buildRow(currentRow, cardBg, txtColor));
          currentRow = [];
        }
      }
    }
    
    // Add remaining items
    if (currentRow.isNotEmpty) {
      rows.add(_buildRow(currentRow, cardBg, txtColor));
    }
    
    return rows;
  }

  Widget _buildRow(List<DashboardService> services, Color cardBg, Color txtColor) {
    return Row(
      children: services.map((service) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.only(left: 15),
            child: _buildGlassyCard(service, cardBg, txtColor),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildGlassyCard(DashboardService service, Color bg, Color txt) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => service.page)),
      child: Container(
        height: service.isWide ? null : 110,
        decoration: BoxDecoration(
          color: bg.withOpacity(0.8),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 8))],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: service.isWide
              ? _buildWideCardContent(service, bg, txt)
              : _buildCompactCardContent(service, bg, txt),
        ),
      ),
    );
  }

  Widget _buildCompactCardContent(DashboardService service, Color bg, Color txt) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: service.color.withOpacity(0.1), shape: BoxShape.circle),
          child: Icon(service.icon, color: service.color, size: 24),
        ),
        const SizedBox(height: 10),
        Text(service.title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: txt, fontFamily: 'Tajawal')),
      ],
    );
  }

  Widget _buildWideCard(DashboardService service, Color bg, Color txt) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => service.page)),
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: bg.withOpacity(0.8),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 8))],
        ),
        child: _buildWideCardContent(service, bg, txt),
      ),
    );
  }

  Widget _buildWideCardContent(DashboardService service, Color bg, Color txt) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: service.color.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
          child: Icon(service.icon, color: service.color, size: 28),
        ),
        const SizedBox(width: 15),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(service.title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: txt, fontFamily: 'Tajawal')),
            if (service.subtitle != null)
              Text(service.subtitle!, style: TextStyle(fontSize: 12, color: Colors.grey, fontFamily: 'Tajawal')),
          ],
        ),
      ],
    );
  }
}

class Bubble {
  double x, y, size, speed;
  Color color;
  Bubble({required this.x, required this.y, required this.size, required this.speed, required this.color});
}

// Dashboard service model for role-based filtering
class DashboardService {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final Widget page;
  final List<String> roles;
  final bool isWide;

  DashboardService({
    required this.title,
    required this.icon,
    required this.color,
    required this.page,
    required this.roles,
    this.subtitle,
    this.isWide = false,
  });
}
