import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class MedicalRecordsPage extends StatefulWidget {
  const MedicalRecordsPage({super.key});

  @override
  State<MedicalRecordsPage> createState() => _MedicalRecordsPageState();
}

class _MedicalRecordsPageState extends State<MedicalRecordsPage> {
  final TextEditingController searchController = TextEditingController();
  String searchTerm = '';

  @override
  void initState() {
    super.initState();
    searchController.addListener(() {
      setState(() {
        searchTerm = searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // --- دالة استعادة المريض (إرجاعه للقائمة النشطة) ---
  void _restorePatient(DocumentSnapshot doc) async {
    var data = doc.data() as Map<String, dynamic>;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("استعادة المريض"),
        content:
            Text("هل تريد إعادة '${data['name']}' إلى قائمة المرضى الحاليين؟"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text("إلغاء")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            onPressed: () async {
              // 1. إضافة للقائمة النشطة
              await FirebaseFirestore.instance.collection('patients').add({
                'name': data['name'],
                'age': data['age'],
                'diagnosis': data['diagnosis'], // نسترجع التشخيص القديم
                'createdAt': FieldValue.serverTimestamp(), // تاريخ دخول جديد
                'history': 'Restored from archive',
              });

              // 2. حذف من الأرشيف
              await doc.reference.delete();

              if (mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('تم استعادة المريض للقائمة النشطة 🔄')),
                );
              }
            },
            child: const Text("استعادة", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // --- دالة الحذف النهائي ---
  void _deletePermanently(DocumentReference ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("حذف نهائي"),
        content: const Text(
            "سيتم حذف هذا السجل تماماً ولن يمكن استعادته. هل أنت متأكد؟"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text("إلغاء")),
          TextButton(
            onPressed: () {
              ref.delete();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم حذف السجل نهائياً 🗑️')),
              );
            },
            child: const Text("حذف", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100, // خلفية موحدة
      appBar: AppBar(
        title:
            const Text("الأرشيف الطبي", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: Colors.blueGrey.shade700,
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
            // --- 1. العنوان والأيقونة (بنفس قياسات الصفحات السابقة) ---
            Center(
              child: Container(
                width: 350,
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  children: [
                    Icon(
                      Icons.inventory_2_rounded,
                      size: 45,
                      color: Colors.blueGrey.shade700,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "سجل الأضبارة",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.blueGrey.shade900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "المرضى الذين تم علاجهم وتسريحهم سابقاً",
                      style: TextStyle(fontSize: 13, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),

            // --- 2. شريط البحث (بنفس قياس الحقول) ---
            Center(
              child: SizedBox(
                width: 350,
                child: TextField(
                  controller: searchController,
                  decoration: InputDecoration(
                    hintText: "بحث في الأرشيف...",
                    prefixIcon:
                        Icon(Icons.search, color: Colors.blueGrey.shade400),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                        vertical: 12, horizontal: 12),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.blueGrey.shade200),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          BorderSide(color: Colors.blueGrey.shade700, width: 2),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // --- 3. القائمة (بنفس العرض 350) ---
            Expanded(
              child: Center(
                child: SizedBox(
                  width: 350,
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('archived_patients')
                        .orderBy('archivedAt', descending: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.folder_off,
                                  size: 50, color: Colors.grey.shade400),
                              const SizedBox(height: 10),
                              const Text("الأرشيف فارغ",
                                  style: TextStyle(color: Colors.grey)),
                            ],
                          ),
                        );
                      }

                      var docs = snapshot.data!.docs;
                      var filteredDocs = docs.where((doc) {
                        var data = doc.data() as Map<String, dynamic>;
                        return data['name']
                            .toString()
                            .toLowerCase()
                            .contains(searchTerm);
                      }).toList();

                      return ListView.builder(
                        itemCount: filteredDocs.length,
                        itemBuilder: (context, index) {
                          var data = filteredDocs[index].data()
                              as Map<String, dynamic>;

                          // تنسيق التاريخ
                          String archiveDate = "---";
                          if (data['archivedAt'] != null) {
                            archiveDate = DateFormat('yyyy-MM-dd').format(
                                (data['archivedAt'] as Timestamp).toDate());
                          }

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
                            child: ExpansionTile(
                              leading: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.blueGrey.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(Icons.folder_shared,
                                    color: Colors.blueGrey.shade700),
                              ),
                              title: Text(
                                data['name'],
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blueGrey.shade900,
                                  fontSize: 16,
                                ),
                              ),
                              subtitle: Text(
                                "تاريخ الأرشفة: $archiveDate",
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.grey),
                              ),
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _buildDetailRow(
                                          "العمر:", "${data['age']}"),
                                      _buildDetailRow("التشخيص السابق:",
                                          "${data['diagnosis']}"),
                                      _buildDetailRow("الحالة عند الخروج:",
                                          "تعافي تام / مكتمل"),
                                      const Divider(),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          // زر الاستعادة
                                          TextButton.icon(
                                            onPressed: () => _restorePatient(
                                                filteredDocs[index]),
                                            icon: const Icon(Icons.restore,
                                                size: 18, color: Colors.orange),
                                            label: const Text("استعادة",
                                                style: TextStyle(
                                                    color: Colors.orange)),
                                          ),
                                          // زر الحذف النهائي
                                          TextButton.icon(
                                            onPressed: () => _deletePermanently(
                                                filteredDocs[index].reference),
                                            icon: const Icon(
                                                Icons.delete_forever,
                                                size: 18,
                                                color: Colors.red),
                                            label: const Text("حذف نهائي",
                                                style: TextStyle(
                                                    color: Colors.red)),
                                          ),
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                              ],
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

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label,
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade700,
                  fontSize: 12)),
          const SizedBox(width: 8),
          Text(value, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}
