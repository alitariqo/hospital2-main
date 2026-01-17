import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../main.dart'; // For localeNotifier and themeNotifier
import 'login_screen.dart';
import '../models/user_model.dart';
import '../utils/commit_tracker.dart';
import 'package:hospital/utils/commit_tracker.dart';

class AdminPanelPage extends StatefulWidget {
  const AdminPanelPage({super.key});

  @override
  State<AdminPanelPage> createState() => _AdminPanelPageState();
}

class _AdminPanelPageState extends State<AdminPanelPage> {
  final TextEditingController adminNameController = TextEditingController();
  final TextEditingController adminEmailController = TextEditingController();
  final TextEditingController adminPasswordController = TextEditingController();

  // Role selection dropdown
  String selectedRole = 'employ';
  final List<String> availableRoles = ['admin', 'doctor', 'employ'];

  // Commit tracker
  final CommitTracker _commitTracker = CommitTracker();

  bool isLoading = false;

  @override
  void dispose() {
    adminNameController.dispose();
    adminEmailController.dispose();
    adminPasswordController.dispose();
    super.dispose();
  }

  // --- Sign Out Function ---
  void _signOut() async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("تسجيل الخروج"),
        content: const Text("هل أنت متأكد أنك تريد تسجيل الخروج؟"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("إلغاء"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              await FirebaseAuth.instance.signOut();
              if (!mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
                (route) => false,
              );
            },
            child: const Text("خروج", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // --- Edit Profile Function ---
  void _showEditProfileDialog() {
    final user = FirebaseAuth.instance.currentUser;
    final nameController = TextEditingController(text: user?.displayName ?? "");

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("تعديل الملف الشخصي"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("سيتم تحديث اسمك في النظام:"),
            const SizedBox(height: 10),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "الاسم الجديد",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("إلغاء"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty) {
                try {
                  await user?.updateDisplayName(nameController.text);
                  await user?.reload();

                  var query = await FirebaseFirestore.instance
                      .collection('users')
                      .where('email', isEqualTo: user?.email)
                      .get();

                  for (var doc in query.docs) {
                    await doc.reference.update({'name': nameController.text});
                  }

                  if (!mounted) return;
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content:
                            Text("تم تحديث الاسم إلى: ${nameController.text}")),
                  );
                } catch (e) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("حدث خطأ: $e")),
                  );
                }
              }
            },
            child: const Text("حفظ"),
          ),
        ],
      ),
    );
  }

  // --- Language Selection Function ---
  void _showLanguageBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "اختر لغة التطبيق",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Text('🇸🇦', style: TextStyle(fontSize: 25)),
                title: const Text("العربية (Arabic)"),
                trailing: localeNotifier.value.languageCode == 'ar'
                    ? const Icon(Icons.check_circle, color: Colors.green)
                    : null,
                onTap: () {
                  localeNotifier.value = const Locale('ar');
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Text('🇺🇸', style: TextStyle(fontSize: 25)),
                title: const Text("English"),
                trailing: localeNotifier.value.languageCode == 'en'
                    ? const Icon(Icons.check_circle, color: Colors.green)
                    : null,
                onTap: () {
                  localeNotifier.value = const Locale('en');
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // --- Add User Function with Role Selection ---
  // Commit: fix(admin): enable role selection in user creation
  // Error Fixed: Previously role was hardcoded, now it's selectable
  Future<void> addUserToFirebase() async {
    if (adminNameController.text.isEmpty ||
        adminEmailController.text.isEmpty ||
        adminPasswordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى ملء كافة الحقول')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      // 1. Create user in Firebase Auth
      UserCredential authResult = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
              email: adminEmailController.text.trim(),
              password: adminPasswordController.text.trim());

      // 2. Save user document to Firestore with selected role
      await FirebaseFirestore.instance
          .collection('users')
          .doc(authResult.user!.uid)
          .set({
        'uid': authResult.user!.uid,
        'name': adminNameController.text,
        'email': adminEmailController.text,
        'role': selectedRole, // FIXED: Now using the selected role instead of hardcoded 'admin'
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Record the commit for adding user with role
      _commitTracker.recordCommit(
        fileName: 'admin_panel_page.dart',
        description: 'Added new user with role selection',
        commitType: CommitType.feat,
        lineNumber: 195,
        solution: 'User: ${adminNameController.text}, Role: $selectedRole',
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                'تمت إضافة المستخدم "${adminNameController.text}" بنجاح كـ ${_getRoleDisplayName(selectedRole)}')),
      );

      adminNameController.clear();
      adminEmailController.clear();
      adminPasswordController.clear();
      selectedRole = 'employ'; // Reset to default
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ: $e')),
      );

      _commitTracker.recordCommit(
        fileName: 'admin_panel_page.dart',
        description: 'Error adding new user',
        commitType: CommitType.fix,
        errorFixed: e.toString(),
        solution: 'Displayed error to admin',
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  // Get Arabic display name for role
  String _getRoleDisplayName(String role) {
    switch (role) {
      case 'admin':
        return 'مدير';
      case 'doctor':
        return 'طبيب';
      case 'employ':
        return 'موظف';
      default:
        return 'موظف';
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentMode, child) {
        bool isDark = currentMode == ThemeMode.dark;
        final textColor = isDark ? Colors.white : Colors.black87;
        final cardColor = isDark ? const Color(0xFF2C2C2C) : Colors.white;
        final primaryColor = const Color(0xFF3FA7D6);

        return Scaffold(
          appBar: AppBar(
            title: const Text("لوحة التحكم"),
            backgroundColor: primaryColor,
            elevation: 0,
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- General Settings Section ---
                    _sectionHeader("عام", textColor),
                    const SizedBox(height: 10),

                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 15, vertical: 10),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(15),
                        border: isDark
                            ? Border.all(color: Colors.grey.shade700)
                            : null,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.indigo.shade900
                                  : Colors.orange.shade50,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isDark
                                  ? Icons.nightlight_round
                                  : Icons.wb_sunny_rounded,
                              color:
                                  isDark ? Colors.indigoAccent : Colors.orange,
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "الوضع الليلي",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                  ),
                                ),
                                Text(
                                  isDark ? "مفعل" : "غير مفعل",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isDark
                                        ? Colors.grey.shade400
                                        : Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: isDark,
                            activeColor: primaryColor,
                            activeTrackColor: primaryColor.withOpacity(0.3),
                            onChanged: (value) {
                              themeNotifier.value =
                                  value ? ThemeMode.dark : ThemeMode.light;
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),

                    // --- Profile and Language Buttons ---
                    Container(
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(15),
                        border: isDark
                            ? Border.all(color: Colors.grey.shade700)
                            : null,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 5,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          _buildSettingsTile(
                            icon: Icons.person,
                            color: Colors.blue,
                            title: "تعديل الملف الشخصي",
                            textColor: textColor,
                            onTap: _showEditProfileDialog,
                          ),
                          Divider(
                              height: 1, color: Colors.grey.withOpacity(0.2)),
                          _buildSettingsTile(
                            icon: Icons.language,
                            color: Colors.purple,
                            title: localeNotifier.value.languageCode == 'ar'
                                ? "اللغة (العربية)"
                                : "Language (English)",
                            textColor: textColor,
                            onTap: _showLanguageBottomSheet,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),

                    // --- Add Users Section ---
                    _sectionHeader("إضافة مستخدمين", textColor),
                    const SizedBox(height: 10),

                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(15),
                        border: isDark
                            ? Border.all(color: Colors.grey.shade700)
                            : null,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "إضافة مستخدم جديد للنظام",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildInputField(adminNameController, "اسم المستخدم",
                              Icons.person, isDark),
                          const SizedBox(height: 15),
                          _buildInputField(adminEmailController,
                              "البريد الإلكتروني", Icons.email, isDark),
                          const SizedBox(height: 15),
                          _buildInputField(adminPasswordController,
                              "كلمة المرور", Icons.lock, isDark),

                          // --- Role Selection Dropdown (RESTORED) ---
                          const SizedBox(height: 15),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF404040)
                                  : Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: isDark
                                      ? Colors.grey.shade700
                                      : Colors.blue.shade100),
                            ),
                            child: DropdownButtonFormField<String>(
                              value: selectedRole,
                              dropdownColor: isDark
                                  ? const Color(0xFF2C2C2C)
                                  : Colors.white,
                              style: TextStyle(
                                  color: isDark ? Colors.white : Colors.black),
                              decoration: const InputDecoration(
                                labelText: "الدور / الصلاحية",
                                prefixIcon: Icon(Icons.security, color: Color(0xFF3FA7D6)),
                                border: InputBorder.none,
                              ),
                              items: availableRoles.map((role) {
                                return DropdownMenuItem(
                                  value: role,
                                  child: Text(_getRoleDisplayName(role)),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  selectedRole = value!;
                                });
                              },
                            ),
                          ),

                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            height: 55,
                            child: ElevatedButton(
                              onPressed: isLoading ? null : addUserToFirebase,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: isLoading
                                  ? const CircularProgressIndicator(
                                      color: Colors.white)
                                  : Text(
                                      "حفظ وإضافة المستخدم كـ ${_getRoleDisplayName(selectedRole)}",
                                      style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 40),

                    // --- Sign Out Button ---
                    SizedBox(
                      width: double.infinity,
                      child: TextButton.icon(
                        onPressed: _signOut,
                        icon: const Icon(Icons.logout, color: Colors.redAccent),
                        label: const Text(
                          "تسجيل الخروج",
                          style: TextStyle(
                              color: Colors.redAccent,
                              fontSize: 16,
                              fontWeight: FontWeight.bold),
                        ),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          backgroundColor: Colors.red.withOpacity(0.1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),
                    Center(
                      child: Text(
                        "Version 1.1.0 - RBAC Enabled",
                        style: TextStyle(
                            color: Colors.grey.withOpacity(0.5), fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // --- Helper Widgets ---
  Widget _sectionHeader(String title, Color color) {
    return Text(
      title,
      style: TextStyle(
        color: color.withOpacity(0.6),
        fontWeight: FontWeight.bold,
        fontSize: 14,
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required Color color,
    required String title,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(fontWeight: FontWeight.w600, color: textColor),
      ),
      trailing: Icon(Icons.arrow_forward_ios,
          size: 16, color: Colors.grey.withOpacity(0.5)),
    );
  }

  Widget _buildInputField(TextEditingController controller, String label,
      IconData icon, bool isDark) {
    return TextField(
      controller: controller,
      obscureText: label == "كلمة المرور",
      style: TextStyle(color: isDark ? Colors.white : Colors.black),
      decoration: InputDecoration(
        labelText: label,
        labelStyle:
            TextStyle(color: isDark ? Colors.grey : Colors.grey.shade700),
        prefixIcon: Icon(icon, color: const Color(0xFF3FA7D6)),
        filled: true,
        fillColor: isDark ? const Color(0xFF404040) : Colors.grey.shade50,
        contentPadding:
            const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
              color: isDark ? Colors.grey.shade700 : Colors.blue.shade100),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF3FA7D6), width: 2),
        ),
      ),
    );
  }
}
