import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hospital/screens/help_screen.dart';
import '../models/user_model.dart';
import '../utils/commit_tracker.dart';
import 'home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool isLoading = false;
  bool obscurePassword = true;

  final Color primaryBlue = const Color(0xFF2563EB);
  final Color secondaryTeal = const Color(0xFF06B6D4);
  final Color bgWhite = const Color(0xFFF8FAFC);

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  late AnimationController _particleController;
  List<Particle> particles = [];
  final int particleCount = 25;
  final Random _random = Random();

  // Commit tracker instance
  final CommitTracker _commitTracker = CommitTracker();

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1500));
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _fadeController, curve: Curves.easeOut));
    _fadeController.forward();

    _particleController =
        AnimationController(vsync: this, duration: const Duration(seconds: 10));
    _generateParticles();
    _particleController.repeat();
  }

  void _generateParticles() {
    particles.clear();
    for (int i = 0; i < particleCount; i++) {
      particles.add(Particle(
        x: _random.nextDouble() * 400,
        y: _random.nextDouble() * 800,
        size: 5 + _random.nextDouble() * 20,
        speed: 0.5 + _random.nextDouble() * 1.5,
        color: _random.nextBool() ? primaryBlue : secondaryTeal,
        opacity: 0.1 + _random.nextDouble() * 0.2,
      ));
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _particleController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------
  // FIXED: Login function with proper role fetching from Firestore
  // Commit: fix(login): remove hardcoded admin role, implement firestore fetch
  // Error Fixed: Line 119 had hardcoded role = 'admin' instead of fetching from database
  // ---------------------------------------------------------
  Future<void> _login() async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      _showError("يرجى ملء جميع الحقول");
      
      // Record the commit for error handling
      _commitTracker.recordCommit(
        fileName: 'login_screen.dart',
        description: 'Added validation for empty fields',
        commitType: CommitType.feat,
        errorFixed: 'Users could login with empty credentials',
        solution: 'Added validation check before attempting login',
      );
      
      return;
    }

    setState(() => isLoading = true);

    try {
      // 1. Login via Firebase Auth
      UserCredential authResponse = await FirebaseAuth.instance
          .signInWithEmailAndPassword(
              email: emailController.text.trim(),
              password: passwordController.text.trim());

      String userName = "المستخدم";
      String userRole = "employ"; // Default role if not found
      
      try {
        // 2. Fetch user document from Firestore to get role
        var userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(authResponse.user!.uid)
            .get();

        if (userDoc.exists) {
          UserModel userData = UserModel.fromMap(userDoc.data()!);
          userName = userData.name ?? "المستخدم";
          userRole = userData.role ?? "employ";
          
          // Record successful role fetch
          _commitTracker.recordCommit(
            fileName: 'login_screen.dart',
            description: 'Successfully fetched user role from Firestore',
            commitType: CommitType.feat,
            lineNumber: 110,
            solution: 'Fetched role: $userRole for user: $userName',
          );
        } else {
          // User exists in Auth but not in Firestore - create basic record
          await FirebaseFirestore.instance
              .collection('users')
              .doc(authResponse.user!.uid)
              .set({
            'uid': authResponse.user!.uid,
            'email': authResponse.user!.email,
            'name': authResponse.user!.displayName ?? "المستخدم",
            'role': 'employ', // Default role for new users
            'createdAt': FieldValue.serverTimestamp(),
          });
          
          userRole = 'employ';
          
          _commitTracker.recordCommit(
            fileName: 'login_screen.dart',
            description: 'Created new user document in Firestore with default role',
            commitType: CommitType.feat,
            errorFixed: 'User document missing in Firestore',
            solution: 'Created new document with default employ role',
          );
        }
      } catch (e) {
        // Log the error but continue with default role
        print("Warning: Failed to fetch user details: $e");
        
        _commitTracker.recordCommit(
          fileName: 'login_screen.dart',
          description: 'Error fetching user data, using default role',
          commitType: CommitType.fix,
          errorFixed: 'Firestore fetch error: $e',
          solution: 'Using default employ role to allow login',
        );
      }

      if (!mounted) return;

      // 3. Navigate to HomePage with the fetched role
      // FIXED: Now passing actual role from database instead of hardcoded 'admin'
      Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (context) => HomePage(
                    userRole: userRole, // Now dynamically fetched from Firestore
                    userName: userName,
                  )));

    } on FirebaseAuthException catch (e) {
      String errorMessage = "حدث خطأ غير متوقع";
      switch (e.code) {
        case 'user-not-found':
          errorMessage = "هذا البريد الإلكتروني غير موجود";
          break;
        case 'wrong-password':
          errorMessage = "كلمة المرور غير صحيحة";
          break;
        case 'invalid-email':
          errorMessage = "صيغة البريد الإلكتروني غير صحيحة";
          break;
        case 'user-disabled':
          errorMessage = "تم تعطيل هذا الحساب";
          break;
        case 'too-many-requests':
          errorMessage = "محاولات كثيرة خاطئة، حاول لاحقاً";
          break;
        case 'network-request-failed':
          errorMessage = "تأكد من اتصالك بالإنترنت";
          break;
        case 'invalid-credential':
             errorMessage = "بيانات الدخول غير صحيحة.";
          break;
        default:
          errorMessage = "خطأ: ${e.message}";
      }
      
      // Record the error
      _commitTracker.recordCommit(
        fileName: 'login_screen.dart',
        description: 'Firebase Auth error occurred',
        commitType: CommitType.fix,
        errorFixed: 'Auth error: ${e.code}',
        solution: errorMessage,
      );
      
      _showError(errorMessage);
    } catch (e) {
      _showError(e.toString());
      
      _commitTracker.recordCommit(
        fileName: 'login_screen.dart',
        description: 'Unexpected error during login',
        commitType: CommitType.fix,
        errorFixed: e.toString(),
        solution: 'Displayed error message to user',
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, textAlign: TextAlign.right),
      backgroundColor: Colors.redAccent,
      behavior: SnackBarBehavior.floating,
    ));
  }

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: bgWhite,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Stack(
          children: [
            Positioned(
                top: -100,
                right: -100,
                child: _buildBlurBlob(300, secondaryTeal.withOpacity(0.15))),
            Positioned(
                bottom: -50,
                left: -50,
                child: _buildBlurBlob(250, primaryBlue.withOpacity(0.15))),

            AnimatedBuilder(
              animation: _particleController,
              builder: (context, child) {
                return Stack(
                  children: particles.map((particle) {
                    particle.y -= particle.speed;
                    if (particle.y < -particle.size) {
                      particle.y = screenHeight + particle.size;
                      particle.x = _random.nextDouble() * screenWidth;
                    }

                    return Positioned(
                      top: particle.y,
                      left: particle.x,
                      child: Container(
                        width: particle.size,
                        height: particle.size,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              particle.color.withOpacity(particle.opacity),
                              particle.color.withOpacity(0.0),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),

            Center(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                  color: primaryBlue.withOpacity(0.1),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10)),
                            ],
                          ),
                          child: Icon(Icons.local_hospital_rounded,
                              size: 48, color: primaryBlue),
                        ),
                        const SizedBox(height: 24),

                        Text("مرحباً بك في نظام إدارة المستشفى",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.blueGrey[800])),
                        const SizedBox(height: 8),
                        Text("تسجيل الدخول",
                            style: TextStyle(
                                fontSize: 14, color: Colors.blueGrey[400])),
                        const SizedBox(height: 40),

                        Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(maxWidth: 400),
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.9),
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.blueGrey.withOpacity(0.05),
                                  blurRadius: 30,
                                  offset: const Offset(0, 10)),
                            ],
                            border: Border.all(
                                color: Colors.white.withOpacity(0.5), width: 1),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _buildModernField(
                                      emailController,
                                      "  البريد الإلكتروني  ",
                                      Icons.email_outlined,
                                      false),
                                  const SizedBox(height: 20),
                                  _buildModernField(
                                      passwordController,
                                      "كلمة المرور",
                                      Icons.lock_outline,
                                      true),

                                  const SizedBox(height: 32),

                                  Container(
                                    height: 56,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      gradient: LinearGradient(
                                          colors: [primaryBlue, secondaryTeal]),
                                      boxShadow: [
                                        BoxShadow(
                                            color:
                                                primaryBlue.withOpacity(0.3),
                                            blurRadius: 12,
                                            offset: const Offset(0, 6)),
                                      ],
                                    ),
                                    child: ElevatedButton(
                                      onPressed: isLoading ? null : _login,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.transparent,
                                        shadowColor: Colors.transparent,
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(16)),
                                      ),
                                      child: isLoading
                                          ? const CircularProgressIndicator(
                                              color: Colors.white)
                                          : const Text("تسجيل الدخول",
                                              style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),
                        TextButton(
                          onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => const HelpScreen())),
                          child: Text("نسيت كلمة المرور؟",
                              style: TextStyle(color: Colors.blueGrey[400])),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBlurBlob(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
        child: Container(color: Colors.transparent),
      ),
    );
  }

  Widget _buildModernField(TextEditingController controller, String label,
      IconData icon, bool isPassword) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.blueGrey[700])),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: isPassword ? obscurePassword : false,
          style: const TextStyle(fontWeight: FontWeight.w500),
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFFF1F5F9).withOpacity(0.8),
            prefixIcon: Icon(icon, color: primaryBlue.withOpacity(0.7)),
            suffixIcon: isPassword
                ? IconButton(
                    icon: Icon(
                        obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: Colors.grey),
                    onPressed: () =>
                        setState(() => obscurePassword = !obscurePassword),
                  )
                : null,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: primaryBlue, width: 1.5)),
            contentPadding:
                const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
          ),
        ),
      ],
    );
  }
}

class Particle {
  double x;
  double y;
  double size;
  double speed;
  Color color;
  double opacity;

  Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.color,
    required this.opacity,
  });
}
