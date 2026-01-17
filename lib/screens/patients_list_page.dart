import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'pdf_service.dart';

class PatientsListPage extends StatefulWidget {
  const PatientsListPage({super.key});

  @override
  State<PatientsListPage> createState() => _PatientsListPageState();
}

class _PatientsListPageState extends State<PatientsListPage> {
  // متغيرات الإدخال
  final TextEditingController nameController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController illnessController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // متغيرات البحث
  final TextEditingController searchController = TextEditingController();
  String searchTerm = '';

  // الألوان
  final Color mainColor = const Color(0xFF3A8FB7);

  @override
  void initState() {
    super.initState();
    searchController.addListener(() {
      setState(() {
        searchTerm = searchController.text.toLowerCase();
      });
    });
  }

  // --- دالة الأرشفة والتسريح (الميزة الجديدة) ---
  void _archivePatient(DocumentSnapshot doc) {
    var data = doc.data() as Map<String, dynamic>;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("تسريح المريض (علاج مكتمل)"),
        content: Text(
            "هل تم علاج المريض '${data['name']}' بالكامل؟\n\nسيتم نقله إلى سجل الأرشيف (الأضبارة) وحذفه من القائمة الحالية."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("إلغاء"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () async {
              try {
                // 1. إضافة نسخة إلى كولكشن الأرشيف
                await FirebaseFirestore.instance
                    .collection('archived_patients')
                    .add({
                  'name': data['name'],
                  'age': data['age'],
                  'diagnosis': data['diagnosis'],
                  'originalCreatedAt': data['createdAt'],
                  'archivedAt': FieldValue.serverTimestamp(), // تاريخ التسريح
                  'status': 'Discharged/Cured'
                });

                // 2. حذف من القائمة الحالية
                await doc.reference.delete();

                if (mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('تم تسريح المريض وحفظه في الأضبارة ✅')),
                  );
                }
              } catch (e) {
                // handle error
              }
            },
            child: const Text("تأكيد التسريح",
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _transferToICU(DocumentSnapshot doc) {
    var data = doc.data() as Map<String, dynamic>;
    // (نفس الكود السابق)
    FirebaseFirestore.instance.collection('icu_patients').add({
      'name': data['name'],
      'age': data['age'],
      'diagnosis': data['diagnosis'],
      'bed': '---',
      'bpm': '0',
      'spo2': '0',
      'status': 'critical',
      'admittedAt': FieldValue.serverTimestamp(),
    });
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('تم التحويل للعناية')));
  }

  void _showLabRequestDialog(String name, String id) {
    // (نفس الكود السابق)
  }

  void _showEditDialog(DocumentSnapshot doc) {
    // (نفس الكود السابق)
  }

  void _showAddDialog() {
    // (نفس الكود السابق)
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("إضافة مريض"),
        content: SizedBox(
          width: 400,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _tf(nameController, "الاسم"),
                const SizedBox(height: 10),
                _tf(ageController, "العمر", isNum: true),
                const SizedBox(height: 10),
                _tf(illnessController, "التشخيص"),
              ],
            ),
          ),
        ),
        actions: [
          ElevatedButton(
              onPressed: _addPatientToFirebase, child: const Text("حفظ"))
        ],
      ),
    );
  }

  Future<void> _addPatientToFirebase() async {
    if (_formKey.currentState!.validate()) {
      await FirebaseFirestore.instance.collection('patients').add({
        'name': nameController.text,
        'age': ageController.text,
        'diagnosis': illnessController.text,
        'createdAt': FieldValue.serverTimestamp(),
      });
      Navigator.pop(context);
      nameController.clear();
      ageController.clear();
      illnessController.clear();
    }
  }

  Widget _tf(TextEditingController c, String lbl, {bool isNum = false}) {
    return TextFormField(
        controller: c,
        decoration:
            InputDecoration(labelText: lbl, border: const OutlineInputBorder()),
        keyboardType: isNum ? TextInputType.number : TextInputType.text,
        validator: (v) => v!.isEmpty ? "مطلوب" : null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f8ff),
      appBar: AppBar(
        title: const Text("سجل المرضى الحاليين",
            style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: mainColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.print, color: Colors.white),
            onPressed: () async {
              var snapshot =
                  await FirebaseFirestore.instance.collection('patients').get();
              await PdfService.generateDoctorsReport(snapshot.docs);
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: mainColor,
        onPressed: _showAddDialog,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextField(
                  controller: searchController,
                  decoration: InputDecoration(
                    hintText: "بحث عن مريض...",
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none),
                  ),
                ),
              ),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('patients')
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData)
                      return const Center(child: CircularProgressIndicator());
                    var docs = snapshot.data!.docs;
                    var filteredDocs = docs
                        .where((doc) =>
                            (doc.data() as Map<String, dynamic>)['name']
                                .toString()
                                .toLowerCase()
                                .contains(searchTerm))
                        .toList();

                    if (filteredDocs.isEmpty)
                      return const Center(child: Text("لا يوجد مرضى حالياً"));

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: filteredDocs.length,
                      itemBuilder: (context, index) {
                        var data =
                            filteredDocs[index].data() as Map<String, dynamic>;
                        var doc = filteredDocs[index];

                        return Card(
                          elevation: 2,
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          child: ExpansionTile(
                            leading: CircleAvatar(
                                backgroundColor: Colors.blue.shade50,
                                child: Icon(Icons.person, color: mainColor)),
                            title: Text(data['name'],
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            subtitle: Text(
                                "العمر: ${data['age']} | التشخيص: ${data['diagnosis']}"),
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Wrap(
                                  alignment: WrapAlignment.center,
                                  spacing: 10,
                                  children: [
                                    // زر الأرشفة (الجديد)
                                    ActionChip(
                                      avatar: const Icon(Icons.check_circle,
                                          size: 16, color: Colors.white),
                                      label: const Text("تسريح/علاج",
                                          style:
                                              TextStyle(color: Colors.white)),
                                      backgroundColor: Colors.green,
                                      onPressed: () => _archivePatient(doc),
                                    ),
                                    // زر العناية
                                    ActionChip(
                                      avatar: const Icon(Icons.local_hospital,
                                          size: 16, color: Colors.white),
                                      label: const Text("عناية ICU",
                                          style:
                                              TextStyle(color: Colors.white)),
                                      backgroundColor: Colors.redAccent,
                                      onPressed: () => _transferToICU(doc),
                                    ),
                                    // زر المختبر
                                    ActionChip(
                                      avatar: const Icon(Icons.science,
                                          size: 16, color: Colors.white),
                                      label: const Text("مختبر",
                                          style:
                                              TextStyle(color: Colors.white)),
                                      backgroundColor: Colors.purple,
                                      onPressed: () => _showLabRequestDialog(
                                          data['name'], doc.id),
                                    ),
                                    // زر التعديل
                                    IconButton(
                                        icon: const Icon(Icons.edit,
                                            color: Colors.orange),
                                        onPressed: () => _showEditDialog(doc)),
                                    // زر الحذف
                                    IconButton(
                                        icon: const Icon(Icons.delete,
                                            color: Colors.red),
                                        onPressed: () =>
                                            doc.reference.delete()),
                                  ],
                                ),
                              )
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
