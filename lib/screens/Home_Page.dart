// home_page.dart
// Role-Based Home Page with Dynamic Menu Generation
// Commit: feat(home): implement role-based grid filtering for menu items

import 'package:flutter/material.dart';
import 'appointment_page.dart';
import 'medical_records_page.dart';
import 'admin_panel_page.dart';
import '../models/user_model.dart';
import '../utils/commit_tracker.dart';

class HomePage extends StatelessWidget {
  final String userRole;
  final String userName;

  const HomePage({super.key, required this.userRole, required this.userName});

  @override
  Widget build(BuildContext context) {
    // Determine user permissions based on role
    final UserModel currentUser = UserModel(
      name: userName,
      role: userRole,
    );

    // Get available menu items based on role
    final menuItems = _getMenuItemsForRole(userRole);

    // Record the commit for role-based menu generation
    final CommitTracker _commitTracker = CommitTracker();
    _commitTracker.recordCommit(
      fileName: 'home_page.dart',
      description: 'Generated menu items based on user role',
      commitType: CommitType.feat,
      solution: 'Role: $userRole, Items: ${menuItems.length}',
    );

    return Scaffold(
      backgroundColor: const Color(0xfff4f8ff),
      appBar: AppBar(
        title: Text("مرحباً، $userName (${currentUser.getRoleDisplayName()})"),
        backgroundColor: const Color(0xFF3FA7D6),
        actions: [
          // Show role badge
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Chip(
              label: Text(currentUser.getRoleDisplayName()),
              backgroundColor: _getRoleColor(userRole),
              labelStyle: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: Center(
        child: SizedBox(
          width: 350,
          child: ListView.builder(
            itemCount: menuItems.length,
            itemBuilder: (context, index) {
              final item = menuItems[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 15),
                child: _buildMenuButton(
                  context,
                  item.title,
                  item.icon,
                  item.color,
                  item.onTap as VoidCallback,
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  // Get menu items based on user role
  List<MenuItem> _getMenuItemsForRole(String role) {
    final allItems = [
      // Available to all authenticated users
      MenuItem(
        title: "حجز المواعيد",
        icon: Icons.calendar_month,
        color: Colors.blue,
        onTap: (context) => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const AppointmentPage())),
      ),
      
      // Admin and Doctor only
      MenuItem(
        title: "الأرشيف الطبي",
        icon: Icons.history_edu,
        color: Colors.orange,
        onTap: (context) => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => const MedicalRecordsPage())),
        roles: ['admin', 'doctor'],
      ),
      
      // Admin only
      MenuItem(
        title: "إدارة المسؤولين",
        icon: Icons.admin_panel_settings,
        color: Colors.redAccent,
        onTap: (context) => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => const AdminPanelPage())),
        roles: ['admin'],
      ),
    ];

    // Filter items based on role
    return allItems.where((item) {
      if (item.roles == null) return true; // Available to all
      return item.roles!.contains(role);
    }).toList();
  }

  // Get color based on role for badge
  Color _getRoleColor(String role) {
    switch (role) {
      case 'admin':
        return Colors.red;
      case 'doctor':
        return Colors.blue;
      case 'employ':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Widget _buildMenuButton(BuildContext context, String title, IconData icon,
      Color color, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: ListTile(
        onTap: onTap,
        tileColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        trailing:
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      ),
    );
  }
}

// Menu item model for role-based filtering
class MenuItem {
  final String title;
  final IconData icon;
  final Color color;
  final List<String>? roles; // null means available to all
  final void Function(BuildContext context) onTap;

  MenuItem({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
    this.roles,
  });
}
