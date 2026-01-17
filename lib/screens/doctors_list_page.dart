import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'add_doctor_page.dart';

class DoctorsListPage extends StatelessWidget {
  const DoctorsListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f8ff),
      appBar: AppBar(
        backgroundColor: const Color(0xFF3A8FB7),
        elevation: 0,
        title: const Text("سجل الأطباء", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF3A8FB7),
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddDoctorPage()),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('doctors')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];

          return Padding(
            padding: const EdgeInsets.all(14.0),
            child: Column(
              children: [
                // --- الجزء العلوي: أيقونة وعنوان فقط ---
                Center(
                  child: Container(
                    width: 350,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.people_outline,
                          size: 45,
                          color: Color(0xFF3A8FB7),
                        ),
                        SizedBox(height: 10),
                        Text(
                          "سجل الكادر الطبي",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2E6F8E),
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          "مراجعة البيانات المسجلة في النظام",
                          style: TextStyle(fontSize: 13, color: Colors.grey),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // --- عرض القائمة ---
                Expanded(
                  child: snapshot.data!.docs.isEmpty
                      ? const Center(
                          child: Text("لا توجد بيانات للأطباء حالياً"),
                        )
                      : Center(
                          child: SizedBox(
                            width: 350,
                            child: ListView.builder(
                              itemCount: docs.length,
                              itemBuilder: (context, index) {
                                var data =
                                    docs[index].data() as Map<String, dynamic>;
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
                                        color: const Color(0xFFE8F4FD),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.medical_services,
                                        color: Color(0xFF3A8FB7),
                                      ),
                                    ),
                                    title: Text(
                                      data['name'] ?? "",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF2E6F8E),
                                      ),
                                    ),
                                    subtitle: Text(
                                      "التخصص: ${data['specialty']} | العمر: ${data['age']}",
                                    ),
                                    trailing: IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: Colors.red,
                                      ),
                                      onPressed: () => _showDeleteDialog(
                                        context,
                                        docs[index].reference,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, DocumentReference ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("حذف طبيب"),
        content: const Text("هل أنت متأكد من مسح بيانات هذا الطبيب من النظام؟"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("إلغاء"),
          ),
          TextButton(
            onPressed: () {
              ref.delete();
              Navigator.pop(context);
            },
            child: const Text(
              "تأكيد الحذف",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
