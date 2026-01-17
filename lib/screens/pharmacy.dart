import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PharmacyPage extends StatefulWidget {
  const PharmacyPage({super.key});

  @override
  State<PharmacyPage> createState() => _PharmacyPageState();
}

class _PharmacyPageState extends State<PharmacyPage> {
  final TextEditingController searchController = TextEditingController();
  String searchTerm = '';

  // الألوان والثوابت
  final Color mainColor = const Color(0xFF3A8FB7);

  @override
  void initState() {
    super.initState();
    // تفعيل البحث الفوري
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

  // --- دالة إضافة دواء جديد ---
  void _showAddMedicineDialog() {
    final nameC = TextEditingController();
    final priceC = TextEditingController();
    final stockC = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Row(
          children: [
            const Icon(Icons.medication, color: Colors.green),
            const SizedBox(width: 10),
            const Text("إضافة دواء جديد"),
          ],
        ),
        content: SizedBox(
          width: 400,
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameC,
                  decoration: const InputDecoration(
                    labelText: "اسم الدواء",
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  validator: (v) => v!.isEmpty ? "مطلوب" : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: priceC,
                  decoration: const InputDecoration(
                    labelText: "السعر (د.ع)",
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  keyboardType: TextInputType.number,
                  validator: (v) => v!.isEmpty ? "مطلوب" : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: stockC,
                  decoration: const InputDecoration(
                    labelText: "الكمية المتوفرة (العدد)",
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  keyboardType: TextInputType.number,
                  validator: (v) => v!.isEmpty ? "مطلوب" : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("إلغاء", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: mainColor),
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                await FirebaseFirestore.instance.collection('pharmacy').add({
                  'name': nameC.text,
                  'price': priceC.text,
                  'stock': int.parse(stockC.text), // حفظ الرقم كـ int للحسابات
                  'createdAt': FieldValue.serverTimestamp(),
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("تمت إضافة الدواء للمخزن ✅")),
                );
              }
            },
            child: const Text("حفظ", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // --- دالة صرف الدواء (تقليل الكمية) ---
  void _dispenseMedicine(DocumentSnapshot doc) async {
    int currentStock = doc['stock'];
    if (currentStock > 0) {
      await doc.reference.update({'stock': currentStock - 1});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("تم صرف قطعة واحدة من ${doc['name']}"),
          duration: const Duration(milliseconds: 800),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("نفذت الكمية! لا يمكن الصرف"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // --- دالة حذف الدواء ---
  void _deleteMedicine(DocumentReference ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("حذف الدواء"),
        content: const Text(
          "هل أنت متأكد من حذف هذا الدواء نهائياً من المخزن؟",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("إلغاء"),
          ),
          TextButton(
            onPressed: () {
              ref.delete();
              Navigator.pop(ctx);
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
      backgroundColor: const Color(0xfff4f8ff),
      appBar: AppBar(
        title: const Text(
          "الصيدلية والمخزون",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: mainColor,
        centerTitle: true,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: mainColor,
        onPressed: _showAddMedicineDialog,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            children: [
              // شريط البحث
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextField(
                  controller: searchController,
                  decoration: InputDecoration(
                    hintText: "بحث عن دواء...",
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              // قائمة الأدوية
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('pharmacy')
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    var docs = snapshot.data!.docs;
                    var filteredDocs = docs.where((doc) {
                      var data = doc.data() as Map<String, dynamic>;
                      return data['name'].toString().toLowerCase().contains(
                        searchTerm,
                      );
                    }).toList();

                    if (filteredDocs.isEmpty) {
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.medical_services_outlined,
                            size: 60,
                            color: Colors.grey.shade300,
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            "المخزن فارغ حالياً",
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: filteredDocs.length,
                      itemBuilder: (context, index) {
                        var data =
                            filteredDocs[index].data() as Map<String, dynamic>;
                        int stock = data['stock'];
                        bool isLowStock = stock < 10; // شرط انخفاض المخزون

                        return Card(
                          elevation: 2,
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: isLowStock
                                ? const BorderSide(
                                    color: Colors.redAccent,
                                    width: 1.5,
                                  ) // إطار أحمر عند النقص
                                : BorderSide.none,
                          ),
                          child: ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: isLowStock
                                    ? Colors.red.shade50
                                    : Colors.green.shade50,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.medication_liquid,
                                color: isLowStock ? Colors.red : Colors.green,
                              ),
                            ),
                            title: Text(
                              data['name'],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("السعر: ${data['price']} د.ع"),
                                Text(
                                  stock == 0
                                      ? "نفذت الكمية!"
                                      : "العدد المتبقي: $stock",
                                  style: TextStyle(
                                    color: isLowStock
                                        ? Colors.red
                                        : Colors.grey[700],
                                    fontWeight: isLowStock
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // زر الصرف السريع
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: stock > 0
                                        ? mainColor
                                        : Colors.grey,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 15,
                                      vertical: 5,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  onPressed: stock > 0
                                      ? () => _dispenseMedicine(
                                          filteredDocs[index],
                                        )
                                      : null,
                                  child: const Text(
                                    "صرف",
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                                const SizedBox(width: 5),
                                // زر الحذف
                                IconButton(
                                  icon: Icon(
                                    Icons.delete_outline,
                                    color: Colors.red.shade300,
                                  ),
                                  onPressed: () => _deleteMedicine(
                                    filteredDocs[index].reference,
                                  ),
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
            ],
          ),
        ),
      ),
    );
  }
}
