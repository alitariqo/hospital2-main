import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart'; // تأكد من المسار
import 'firebase_options.dart'; // تأكد أنه موجود
import 'package:firebase_auth/firebase_auth.dart';
// --- المتغيرات العامة للتحكم بالثيم واللغة ---
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);
final ValueNotifier<Locale> localeNotifier = ValueNotifier(const Locale('ar'));

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // المستمع الأول: للوضع الليلي
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, ThemeMode currentMode, __) {
        
        // المستمع الثاني: للغة
        return ValueListenableBuilder<Locale>(
          valueListenable: localeNotifier,
          builder: (_, Locale currentLocale, __) {
            
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'Medical App',
              
              // إعدادات اللغة
              locale: currentLocale,
              supportedLocales: const [Locale('ar'), Locale('en')],
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],

              // إعدادات الثيم (فاتح وغامق)
              themeMode: currentMode,
              
              // الثيم الفاتح (Light Theme)
              theme: ThemeData(
                brightness: Brightness.light,
                primarySwatch: Colors.blue,
                fontFamily: 'Tajawal',
                scaffoldBackgroundColor: const Color(0xFFFAFAFA),
                appBarTheme: const AppBarTheme(
                  backgroundColor: Color(0xFFFAFAFA),
                  foregroundColor: Colors.black,
                ),
              ),

              // الثيم المظلم (Dark Theme)
              darkTheme: ThemeData(
                brightness: Brightness.dark,
                primarySwatch: Colors.blue,
                fontFamily: 'Tajawal',
                scaffoldBackgroundColor: const Color(0xFF111827), // خلفية داكنة جداً
                cardColor: const Color(0xFF1F2937), // لون البطاقات في الليلي
                appBarTheme: const AppBarTheme(
                  backgroundColor: Color(0xFF111827),
                  foregroundColor: Colors.white,
                ),
              ),

              home: const AuthWrapper(),
            );
          },
        );
      },
    );
  }
}

// فحص حالة الدخول

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasData) {
          return const DashboardScreen();
        }
        return const LoginPage();
      },
    );
  }
}