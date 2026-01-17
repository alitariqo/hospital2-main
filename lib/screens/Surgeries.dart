import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // استيراد الفايربيز

class SurgeriesPage extends StatefulWidget {
  const SurgeriesPage({super.key});

  @override
  State<SurgeriesPage> createState() => _SurgeriesPageState();
}

class _SurgeriesPageState extends State<SurgeriesPage> {
  final TextEditingController _patientName = TextEditingController();
  final TextEditingController _surgeryType = TextEditingController();
  final TextEditingController _doctor = TextEditingController();
  final TextEditingController _date = TextEditingController();
  final TextEditingController _notes = TextEditingController();

  // دالة لإضافة العملية الجراحية إلى الفايربيز
  void _addSurgeryToFirebase() async {
    if (_patientName.text.isEmpty || _surgeryType.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إدخال اسم المريض ونوع العملية')),
      );
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('surgeries').add({
        "patientName": _patientName.text,
        "surgeryType": _surgeryType.text,
        "doctor": _doctor.text,
        "date": _date.text,
        "notes": _notes.text,
        "createdAt": FieldValue.serverTimestamp(), // توقيت الإضافة للترتيب
      });

      // مسح الحقول بعد النجاح
      _patientName.clear();
      _surgeryType.clear();
      _doctor.clear();
      _date.clear();
      _notes.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم تسجيل العملية بنجاح في السحابة')),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('خطأ في الإرسال: $e')));
    }
  }

  @override
  void dispose() {
    _patientName.dispose();
    _surgeryType.dispose();
    _doctor.dispose();
    _date.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text(
          "العمليات الجراحية",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF3A8FB7),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child: Column(
            children: [
              // نموذج الإدخال (Form)
              Container(
                width: 350,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.medical_services_outlined,
                      size: 40,
                      color: Color(0xFF3A8FB7),
                    ),
                    const SizedBox(height: 10),
                    _buildInputField(_patientName, "اسم المريض", Icons.person),
                    const SizedBox(height: 12),
                    _buildInputField(
                      _surgeryType,
                      "نوع العملية",
                      Icons.local_hospital,
                    ),
                    const SizedBox(height: 12),
                    _buildInputField(_doctor, "الطبيب المسؤول", Icons.people),
                    const SizedBox(height: 12),
                    _buildInputField(
                      _date,
                      "التاريخ (يوم-شهر-سنة)",
                      Icons.calendar_today,
                    ),
                    const SizedBox(height: 12),
                    _buildNotesField(),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _addSurgeryToFirebase,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3A8FB7),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          "حفظ العملية",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // عنوان قائمة العمليات السحابية
              const Text(
                "قائمة العمليات المسجلة (مباشر)",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2E6F8E),
                ),
              ),
              const SizedBox(height: 12),

              // عرض البيانات من Firestore
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('surgeries')
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(
                      child: Text("لا توجد عمليات مسجلة حالياً"),
                    );
                  }

                  final surgeryDocs = snapshot.data!.docs;

                  return SizedBox(
                    width: 350,
                    child: ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: surgeryDocs.length,
                      itemBuilder: (context, i) {
                        var doc = surgeryDocs[i];
                        var surgery = doc.data() as Map<String, dynamic>;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: ListTile(
                            leading: const CircleAvatar(
                              backgroundColor: Color(0xFFE8F4FD),
                              child: Icon(
                                Icons.medical_services,
                                color: Color(0xFF3A8FB7),
                              ),
                            ),
                            title: Text(
                              surgery["patientName"] ?? "",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              "العملية: ${surgery["surgeryType"]}\nالطبيب: ${surgery["doctor"]} | ${surgery["date"]}",
                            ),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              onPressed: () {
                                // حذف العملية من الفايربيز
                                doc.reference.delete();
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ودجت حقل الملاحظات
  Widget _buildNotesField() {
    return TextField(
      controller: _notes,
      maxLines: 2,
      decoration: InputDecoration(
        labelText: "ملاحظات جراحية",
        alignLabelWithHint: true,
        filled: true,
        fillColor: Colors.grey.shade50,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.blue.shade100),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF3A8FB7), width: 2),
        ),
      ),
    );
  }

  // دالة لإنشاء حقول الإدخال
  Widget _buildInputField(
    TextEditingController controller,
    String label,
    IconData icon,
  ) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF3A8FB7)),
        filled: true,
        fillColor: Colors.grey.shade50,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.blue.shade100),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF3A8FB7), width: 2),
        ),
      ),
    );
  }
}
