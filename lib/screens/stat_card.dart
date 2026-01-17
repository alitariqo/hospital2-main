import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StatCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final String collectionName; // اسم الكولكشن
  final VoidCallback onTap;

  const StatCard({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.collectionName,
    required this.onTap,
  });

  // --- دالة التحديث الدوري (كل دقيقة واحدة) ---
  Stream<QuerySnapshot> _getPeriodicStream() async* {
    // 1. الجلبة الأولى (فورية) لكي لا يظهر "صفر" عند فتح التطبيق
    yield await FirebaseFirestore.instance.collection(collectionName).get();

    // 2. تكرار الجلب كل دقيقة واحدة (Minutes: 1)
    await for (final _ in Stream.periodic(const Duration(minutes: 1))) {
      yield await FirebaseFirestore.instance.collection(collectionName).get();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 1. الأيقونة
              CircleAvatar(
                radius: 30,
                backgroundColor: color.withOpacity(0.1),
                child: Icon(icon, size: 30, color: color),
              ),
              const SizedBox(height: 15),

              // 2. العنوان
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                  fontFamily: 'Tajawal',
                ),
              ),
              const SizedBox(height: 10),

              // 3. الرقم (يتحدث كل دقيقة)
              StreamBuilder<QuerySnapshot>(
                stream: _getPeriodicStream(), // استدعاء الدالة
                builder: (context, snapshot) {
                  // تحديد الرقم الهدف
                  int targetCount = 0;
                  if (snapshot.hasData) {
                    targetCount = snapshot.data!.docs.length;
                  }

                  // في حالة الانتظار الأول فقط
                  if (snapshot.connectionState == ConnectionState.waiting &&
                      !snapshot.hasData) {
                    return SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: color),
                    );
                  }

                  // عرض الرقم مع أنميشن ناعم
                  return TweenAnimationBuilder<double>(
                    tween: Tween<double>(
                      begin: 0,
                      end: targetCount.toDouble(),
                    ),
                    duration: const Duration(milliseconds: 1500),
                    curve: Curves.easeOutExpo,
                    builder: (context, value, child) {
                      return Text(
                        value.toInt().toString(),
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                          fontFamily: 'Tajawal',
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
