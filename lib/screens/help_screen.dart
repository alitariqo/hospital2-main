import 'package:flutter/material.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'مركز المساعدة',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF3A8FB7),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 750, // قمت بزيادة العرض قليلاً ليسمح ببطاقتين بجوار بعض
          ),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            // LayoutBuilder يساعدنا في معرفة عرض الشاشة الحالي لتحديد حجم البطاقة
            child: LayoutBuilder(
              builder: (context, constraints) {
                // إذا كان العرض أكبر من 600 (تابلت أو ويب) نجعل البطاقة تأخذ نصف العرض
                // إذا كان موبايل، تأخذ العرض كامل
                double cardWidth = constraints.maxWidth > 600
                    ? (constraints.maxWidth / 2) -
                          15 // نصف العرض ناقص المسافات
                    : double.infinity; // العرض كامل

                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20),
                      const Icon(
                        Icons.help_outline,
                        size: 60,
                        color: Color(0xFF3A8FB7),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'نصائح لتسجيل الدخول',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2E6F8E),
                        ),
                      ),
                      const SizedBox(height: 30),

                      // --- هنا التغيير الرئيسي: استخدام Wrap ---
                      Wrap(
                        spacing: 20, // المسافة الأفقية بين الكروت
                        runSpacing: 20, // المسافة الرأسية بين الصفوف
                        alignment: WrapAlignment.center,
                        children: [
                          // قمت بتغليف كل بطاقة بـ SizedBox لتحديد عرضها
                          SizedBox(
                            width: cardWidth,
                            child: _buildTipCard(
                              icon: Icons.email,
                              title: 'البريد الإلكتروني',
                              tips: [
                                'تأكد من كتابة البريد بشكل صحيح',
                                'تأكد من عدم وجود مسافات زائدة',
                              ],
                            ),
                          ),
                          SizedBox(
                            width: cardWidth,
                            child: _buildTipCard(
                              icon: Icons.lock,
                              title: 'كلمة المرور',
                              tips: [
                                'تأكد من لغة لوحة المفاتيح',
                                'تأكد من حالة CAPS LOCK',
                              ],
                            ),
                          ),
                          SizedBox(
                            width: cardWidth,
                            child: _buildTipCard(
                              icon: Icons.wifi,
                              title: 'اتصال الشبكة',
                              tips: [
                                'تأكد من اتصال جهازك بالإنترنت',
                                'أعد تحميل الصفحة عند الضرورة',
                                'تأكد من توفر الخدمة',
                              ],
                            ),
                          ),
                          SizedBox(
                            width: cardWidth,
                            child: _buildTipCard(
                              icon: Icons.device_unknown,
                              title: 'مشاكل أخرى',
                              tips: [
                                'أعد تشغيل التطبيق',
                                'تأكد من تحديث التطبيق',
                                'تواصل مع الدعم الفني',
                              ],
                            ),
                          ),
                        ],
                      ),

                      // ---------------------------------------
                      const SizedBox(height: 30),
                      // قسم الدعم الفني يبقى كما هو بالعرض الكامل
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F4FD),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF3A8FB7),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'الدعم الفني',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2E6F8E),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: const [
                                Icon(
                                  Icons.phone,
                                  color: Color(0xFF3A8FB7),
                                  size: 20,
                                ),
                                SizedBox(width: 10),
                                Text(
                                  '07708146435',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: const [
                                Icon(
                                  Icons.email,
                                  color: Color(0xFF3A8FB7),
                                  size: 20,
                                ),
                                SizedBox(width: 10),
                                Text(
                                  'atohsa2@gmail.com',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTipCard({
    required IconData icon,
    required String title,
    required List<String> tips,
  }) {
    return Container(
      // جعلنا الارتفاع ديناميكياً ليناسب المحتوى
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF3A8FB7), size: 22),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2E6F8E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...tips.map(
            (tip) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 4.0),
                    child: Icon(
                      Icons.check_circle,
                      size: 14,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(tip, style: const TextStyle(fontSize: 15)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
