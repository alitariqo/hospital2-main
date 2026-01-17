import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart'; // المكتبة المطلوبة

class AppointmentPage extends StatefulWidget {
  const AppointmentPage({super.key});

  @override
  State<AppointmentPage> createState() => _AppointmentPageState();
}

class _AppointmentPageState extends State<AppointmentPage> {
  // لاحظ: استغنينا عن doctorController لأننا سنختار الطبيب من القائمة
  final TextEditingController patientController = TextEditingController();
  final TextEditingController dateController = TextEditingController();

  // متغيرات لتخزين بيانات الطبيب المختار
  String? selectedDoctorName;
  String? selectedDoctorPhone;

  // دالة إرسال الواتساب
  // دالة إرسال الواتساب المحسنة
  Future<void> _sendWhatsAppMessage(String phone, String msg) async {
    // 1. تنظيف الرقم من المسافات
    String formattedPhone = phone.trim();

    // 2. إذا كان الرقم يبدأ بـ 0، نحذفه (مثلاً 077 يصبح 77)
    if (formattedPhone.startsWith('0')) {
      formattedPhone = formattedPhone.substring(1);
    }

    // 3. إذا لم يبدأ بمفتاح العراق 964، نضيفه
    if (!formattedPhone.startsWith('964')) {
      formattedPhone = '964$formattedPhone';
    }

    // رابط الواتساب الرسمي
    final Uri url = Uri.parse(
      "https://wa.me/$formattedPhone?text=${Uri.encodeComponent(msg)}",
    );

    try {
      // محاولة الفتح بوضع خارجي (تطبيق الواتساب)
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا يمكن فتح الواتساب، تأكد من تثبيته')),
      );
    }
  }

  // نافذة تأكيد الإرسال
  void _showWhatsAppDialog(String phone, String msg) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.chat, color: Colors.green),
            SizedBox(width: 10),
            Text("إشعار الطبيب"),
          ],
        ),
        content: const Text("هل تريد إرسال تفاصيل الحجز للطبيب عبر واتساب؟"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("لا"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () {
              Navigator.pop(ctx);
              _sendWhatsAppMessage(phone, msg);
            },
            child: const Text(
              "نعم، أرسل",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // دالة الإضافة السحابية
  void addAppointmentToFirebase() async {
    if (patientController.text.isEmpty || selectedDoctorName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى اختيار الطبيب واسم المريض')),
      );
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('appointments').add({
        "doctor": selectedDoctorName,
        "doctorPhone": selectedDoctorPhone, // حفظنا الرقم لنستخدمه لاحقاً
        "patient": patientController.text,
        "date": dateController.text,
        "createdAt": FieldValue.serverTimestamp(),
      });

      // تجهيز الرسالة
      String message = "مرحباً د. $selectedDoctorName 👋\n"
          "لديك حجز جديد:\n"
          "المريض: ${patientController.text}\n"
          "التوقيت: ${dateController.text}";

      // عرض نافذة الواتساب إذا كان للطبيب رقم
      if (selectedDoctorPhone != null && selectedDoctorPhone!.isNotEmpty) {
        _showWhatsAppDialog(selectedDoctorPhone!, message);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم الحجز (لا يوجد رقم هاتف لهذا الطبيب)'),
          ),
        );
      }

      patientController.clear();
      dateController.clear();
      // نعيد تعيين الاختيار
      setState(() {
        selectedDoctorName = null;
        selectedDoctorPhone = null;
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء الحجز: $e')));
    }
  }

  @override
  void dispose() {
    patientController.dispose();
    dateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text(
          "حجز المواعيد",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF3FA7D6),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          children: [
            // --- العنوان (تصميمك الأصلي) ---
            Center(
              child: Container(
                width: 350,
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: const Column(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 40,
                      color: Color(0xFF3FA7D6),
                    ),
                    SizedBox(height: 10),
                    Text(
                      "إضافة موعد",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2A7A9E),
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "جدولة موعد جديد للمريض",
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // --- اختيار الطبيب (Dropdown) بنفس تصميم الحقول ---
            Center(
              child: SizedBox(
                width: 350, // الحجم ثابت كما طلبت
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('doctors')
                      .snapshots(),
                  builder: (context, snapshot) {
                    List<DropdownMenuItem<String>> doctorItems = [];
                    if (snapshot.hasData) {
                      for (var doc in snapshot.data!.docs) {
                        var data = doc.data() as Map<String, dynamic>;
                        // نمرر الاسم والرقم مفصولين بفاصلة |
                        doctorItems.add(
                          DropdownMenuItem(
                            value: "${data['name']}|${data['phone'] ?? ''}",
                            child: Text(data['name']),
                          ),
                        );
                      }
                    }
                    return DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        labelText: "اختر الطبيب",
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 12,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.blue.shade100),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFF3FA7D6),
                            width: 2,
                          ),
                        ),
                      ),
                      items: doctorItems,
                      onChanged: (val) {
                        if (val != null) {
                          var parts = val.split('|');
                          setState(() {
                            selectedDoctorName = parts[0];
                            selectedDoctorPhone =
                                parts.length > 1 ? parts[1] : '';
                          });
                        }
                      },
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),

            // --- حقل اسم المريض ---
            Center(
              child: SizedBox(
                width: 350,
                child: _buildField(patientController, "اسم المريض"),
              ),
            ),
            const SizedBox(height: 12),

            // --- حقل التاريخ والوقت ---
            Center(
              child: SizedBox(
                width: 350,
                child: _buildField(
                  dateController,
                  "التاريخ والوقت (مثال: 15-01 الساعة 10:00)",
                ),
              ),
            ),
            const SizedBox(height: 20),

            // --- زر الحجز ---
            Center(
              child: SizedBox(
                width: 350,
                child: ElevatedButton(
                  onPressed: addAppointmentToFirebase,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3FA7D6),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 3,
                  ),
                  child: const Text(
                    "تأكيد حجز الموعد",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // --- عنوان القائمة ---
            Center(
              child: SizedBox(
                width: 350,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "قائمة المواعيد المجدولة",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2A7A9E),
                      ),
                    ),
                    Icon(Icons.schedule, color: Color(0xFF3FA7D6)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // --- القائمة ---
            Expanded(
              child: Center(
                child: SizedBox(
                  width: 350,
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('appointments')
                        .orderBy('createdAt', descending: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final docs = snapshot.data?.docs ?? [];

                      return ListView.builder(
                        itemCount: docs.length,
                        itemBuilder: (context, i) {
                          var doc = docs[i];
                          var a = doc.data() as Map<String, dynamic>;

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(14),
                              leading: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE3F2FD),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.event_available,
                                  color: Color(0xFF3FA7D6),
                                  size: 28,
                                ),
                              ),
                              title: Text(
                                a["patient"] ?? "",
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2A7A9E),
                                ),
                              ),
                              subtitle: Text(
                                "الطبيب: ${a["doctor"]} | التوقيت: ${a["date"]}",
                              ),
                              // الأزرار الجانبية (واتساب + حذف)
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // زر الواتساب (يظهر فقط إذا كان هناك رقم)
                                  if (a['doctorPhone'] != null &&
                                      a['doctorPhone'] != "")
                                    IconButton(
                                      icon: const Icon(
                                        Icons.chat,
                                        color: Colors.green,
                                      ),
                                      onPressed: () {
                                        String msg =
                                            "تذكير: دكتور ${a['doctor']}، لديك مريض ${a['patient']} في الموعد ${a['date']}";
                                        _sendWhatsAppMessage(
                                          a['doctorPhone'],
                                          msg,
                                        );
                                      },
                                    ),
                                  // زر الحذف
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                    onPressed: () => doc.reference.delete(),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ودجت حقل الإدخال كما هي تماماً
  Widget _buildField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 12,
          horizontal: 12,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.blue.shade100),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF3FA7D6), width: 2),
        ),
      ),
    );
  }
}
