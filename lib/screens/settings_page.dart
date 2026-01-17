import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../main.dart'; // لاستيراد themeNotifier و localeNotifier
import './localization_helper.dart'; // لاستيراد ملف الترجمة
import 'login_screen.dart'; // تأكد من مسار صفحة تسجيل الدخول

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // تحديد الألوان بناءً على الثيم الحالي
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1F2937) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          T.t(context, 'settings_title'), // ترجمة العنوان
          style: const TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        foregroundColor: Theme.of(context).appBarTheme.foregroundColor,
      ),
      // Align و ConstrainedBox يضمنان أن المحتوى لا يمتد بشكل قبيح على الشاشات العريضة
      body: Align(
        alignment: Alignment.topCenter, 
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600), // أقصى عرض 600 بكسل
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                // --- قسم التخصيص ---
                _buildSectionHeader(context, isDark ? "Customization" : "التخصيص"),
                
                // 1. زر الوضع الليلي
                ValueListenableBuilder<ThemeMode>(
                  valueListenable: themeNotifier,
                  builder: (_, mode, __) {
                    return _buildSettingTile(
                      color: cardColor,
                      textColor: textColor,
                      icon: isDark ? Icons.dark_mode : Icons.light_mode,
                      iconColor: Colors.purple,
                      title: T.t(context, 'dark_mode'),
                      trailing: Switch(
                        value: mode == ThemeMode.dark,
                        activeColor: Colors.purple,
                        onChanged: (value) {
                          themeNotifier.value = value ? ThemeMode.dark : ThemeMode.light;
                        },
                      ),
                    );
                  },
                ),
                
                // 2. زر اللغة
                _buildSettingTile(
                  color: cardColor,
                  textColor: textColor,
                  icon: Icons.language,
                  iconColor: Colors.orange,
                  title: T.t(context, 'language'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        T.t(context, 'current_lang'), // يعرض اللغة الحالية
                        style: TextStyle(color: Colors.grey[500], fontSize: 14, fontFamily: 'Tajawal'),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
                    ],
                  ),
                  onTap: () {
                    _showLanguageBottomSheet(context);
                  },
                ),

                const SizedBox(height: 30),

                // --- قسم الحساب ---
                _buildSectionHeader(context, isDark ? "Account" : "الحساب"),

                // 3. زر تسجيل الخروج
                _buildSettingTile(
                  color: cardColor,
                  textColor: Colors.redAccent,
                  icon: Icons.logout,
                  iconColor: Colors.redAccent,
                  title: T.t(context, 'logout'),
                  trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.redAccent.withOpacity(0.5)),
                  onTap: () async {
                    await FirebaseAuth.instance.signOut();
                    if (context.mounted) {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (context) => const LoginPage()),
                        (route) => false,
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- تصميم البطاقة (Tile) ---
  Widget _buildSettingTile({
    required Color color,
    required Color textColor,
    required IconData icon,
    required Color iconColor,
    required String title,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8), // مسافة بين البطاقات
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(16),
        elevation: 0.5, // ظل خفيف جداً
        shadowColor: Colors.black.withOpacity(0.1),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18), // الحشوة الداخلية
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: iconColor, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Tajawal',
                    ),
                  ),
                ),
                if (trailing != null) trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- عنوان القسم ---
  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, right: 10, left: 10),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          title,
          style: TextStyle(
            color: Colors.grey[500],
            fontSize: 13,
            fontWeight: FontWeight.w500,
            fontFamily: 'Tajawal',
          ),
        ),
      ),
    );
  }

  // --- نافذة تغيير اللغة ---
  void _showLanguageBottomSheet(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1F2937) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                T.t(context, 'choose_language'),
                style: TextStyle(
                  fontSize: 18, 
                  fontWeight: FontWeight.bold, 
                  fontFamily: 'Tajawal',
                  color: isDark ? Colors.white : Colors.black87
                ),
              ),
              const SizedBox(height: 24),
              _buildLanguageOption(context, "العربية", "🇸🇦", const Locale('ar')),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8.0),
                child: Divider(height: 1),
              ),
              _buildLanguageOption(context, "English", "🇺🇸", const Locale('en')),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLanguageOption(BuildContext context, String text, String flag, Locale locale) {
    final isSelected = Localizations.localeOf(context).languageCode == locale.languageCode;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListTile(
      leading: Text(flag, style: const TextStyle(fontSize: 28)),
      title: Text(
        text, 
        style: TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 16,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isDark ? Colors.white : Colors.black87,
        )
      ),
      trailing: isSelected 
        ? const Icon(Icons.check_circle, color: Colors.blue) 
        : null,
      onTap: () {
        localeNotifier.value = locale;
        Navigator.pop(context);
      },
    );
  }
}