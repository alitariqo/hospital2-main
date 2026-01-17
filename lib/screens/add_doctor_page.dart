import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddDoctorPage extends StatefulWidget {
  const AddDoctorPage({super.key});

  @override
  State<AddDoctorPage> createState() => _AddDoctorPageState();
}

class _AddDoctorPageState extends State<AddDoctorPage> {
  final TextEditingController name = TextEditingController();
  final TextEditingController age = TextEditingController();
  final TextEditingController specialty = TextEditingController();
  // 1. إضافة متحكم الهاتف
  final TextEditingController phone = TextEditingController();

  // دالة الإضافة السحابية لـ Firebase
  void addDoctorToFirebase() async {
    // التحقق من الاسم والرقم
    if (name.text.isEmpty || phone.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إدخال الاسم ورقم الهاتف')),
      );
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('doctors').add({
        "name": name.text,
        "age": age.text,
        "specialty": specialty.text,
        "phone": phone.text, // 2. حفظ الهاتف
        "createdAt": FieldValue.serverTimestamp(),
      });

      // مسح الحقول بعد النجاح
      name.clear();
      age.clear();
      specialty.clear();
      phone.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تمت إضافة الطبيب بنجاح إلى السحابة')),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ: $e')));
    }
  }

  @override
  void dispose() {
    name.dispose();
    age.dispose();
    specialty.dispose();
    phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f8ff),
      appBar: AppBar(
        backgroundColor: const Color(0xff1e88e5),
        elevation: 0,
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
                      Icons.add_circle_outline,
                      size: 40,
                      color: Color(0xff1e88e5),
                    ),
                    SizedBox(height: 10),
                    Text(
                      "إضافة طبيب",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff0d47a1),
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "أدخل بيانات الطبيب الجديد",
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // --- حقل الاسم ---
            Center(
              child: SizedBox(
                width: 350, // نفس العرض الذي طلبته
                child: _buildInputField(
                  controller: name,
                  label: "اسم الطبيب",
                  icon: Icons.person,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // --- حقل التخصص ---
            Center(
              child: SizedBox(
                width: 350,
                child: _buildInputField(
                  controller: specialty,
                  label: "التخصص",
                  icon: Icons.medical_services,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // --- حقل رقم الهاتف (الجديد بنفس التصميم) ---
            Center(
              child: SizedBox(
                width: 350, // التزمنا بنفس العرض تماماً
                child: _buildInputField(
                  controller: phone,
                  label: "رقم الهاتف (964...)",
                  icon: Icons.phone,
                  type: TextInputType.phone,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // --- حقل العمر ---
            Center(
              child: SizedBox(
                width: 350,
                child: _buildInputField(
                  controller: age,
                  label: "العمر",
                  icon: Icons.numbers,
                  type: TextInputType.number,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // زر الإضافة
            Center(
              child: SizedBox(
                width: 350,
                child: ElevatedButton(
                  onPressed: addDoctorToFirebase,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff1e88e5),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 3,
                  ),
                  child: const Text(
                    "إضافة الطبيب",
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
                      "قائمة الأطباء",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff0d47a1),
                      ),
                    ),
                    Icon(Icons.people, color: Color(0xff1e88e5)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // --- القائمة ---
            Expanded(
              child: SizedBox(
                width: 350,
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('doctors')
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final doctorDocs = snapshot.data?.docs ?? [];

                    return ListView.builder(
                      itemCount: doctorDocs.length,
                      itemBuilder: (context, i) {
                        var doc = doctorDocs[i];
                        var d = doc.data() as Map<String, dynamic>;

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
                                color: const Color(0xffe3f2fd),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.local_hospital,
                                color: Color(0xff1e88e5),
                                size: 28,
                              ),
                            ),
                            title: Text(
                              d["name"] ?? "",
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Color(0xff0d47a1),
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'التخصص: ${d["specialty"]}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                // عرض الرقم هنا للتأكد من حفظه
                                if (d["phone"] != null)
                                  Text(
                                    'الهاتف: ${d["phone"]}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                              ],
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => doc.reference.delete(),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- ودجت حقل الإدخال كما هي تماماً بتصميمك ---
  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType type = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: type,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xff1e88e5)),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 12,
          horizontal: 12,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.blue.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xff1e88e5), width: 2),
        ),
      ),
    );
  }
}
