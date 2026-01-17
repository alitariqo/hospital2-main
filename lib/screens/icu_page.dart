import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ICUPage extends StatefulWidget {
  const ICUPage({super.key});

  @override
  State<ICUPage> createState() => _ICUPageState();
}

class _ICUPageState extends State<ICUPage> {
  // دالة لتحديث العلامات الحيوية (محاكاة الأجهزة)
  void _updateVitalsDialog(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    final bpmController = TextEditingController(text: data['bpm'] ?? '0');
    final spo2Controller = TextEditingController(text: data['spo2'] ?? '0');
    final statusController =
        TextEditingController(text: data['status'] ?? 'Stable');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("تحديث المؤشرات الحيوية"),
        content: SizedBox(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: bpmController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "نبضات القلب (BPM)",
                  suffixText: "bpm",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: spo2Controller,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "تشبع الأكسجين (SpO2)",
                  suffixText: "%",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: statusController,
                decoration: const InputDecoration(
                  labelText: "الحالة العامة",
                  hintText: "مثال: مستقر، حرج، يتحسن",
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("إلغاء"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              await doc.reference.update({
                'bpm': bpmController.text,
                'spo2': spo2Controller.text,
                'status': statusController.text,
              });
              if (mounted) Navigator.pop(context);
            },
            child: const Text("تحديث الشاشة",
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // دالة لإخراج المريض من العناية (تفريغ السرير)
  void _dischargePatient(DocumentReference ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("إخراج المريض"),
        content: const Text("هل تعافى المريض وسيتم إخراجه من العناية المركزة؟"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("إلغاء")),
          TextButton(
            onPressed: () {
              ref.delete();
              Navigator.pop(context);
            },
            child: const Text("تأكيد الإخراج",
                style: TextStyle(color: Colors.green)),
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
          "غرفة العناية المركزة (ICU)",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.redAccent.shade700, // لون يعبر عن الطوارئ
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // شريط التنبيه العلوي
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            color: Colors.red.shade50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.monitor_heart, color: Colors.red.shade700),
                const SizedBox(width: 10),
                Text(
                  "المراقبة الحية: يرجى تحديث البيانات يدوياً عند تغيير القراءات",
                  style: TextStyle(
                    color: Colors.red.shade900,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // شبكة الأسرة (Grid)
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('icu_patients')
                  .orderBy('admittedAt', descending: true)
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
                        Icon(Icons.bed_outlined,
                            size: 60, color: Colors.grey.shade300),
                        const SizedBox(height: 10),
                        const Text("جميع الأسرة فارغة",
                            style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 400, // عرض الكارت
                    childAspectRatio: 1.4, // نسبة الطول للعرض
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    var data = snapshot.data!.docs[index].data()
                        as Map<String, dynamic>;
                    var doc = snapshot.data!.docs[index];

                    // تحديد لون الحالة بناءً على الأكسجين (منطق بسيط)
                    int spo2 = int.tryParse(data['spo2'].toString()) ?? 99;
                    bool isCritical =
                        spo2 < 90; // إذا الأكسجين أقل من 90 يعتبر خطر

                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.black87, // خلفية سوداء مثل شاشات المستشفى
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isCritical
                              ? Colors.redAccent
                              : Colors.greenAccent.withOpacity(0.5),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // رأس الكارت (اسم المريض)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade900,
                              borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(14)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.person,
                                        color: Colors.white, size: 18),
                                    const SizedBox(width: 8),
                                    Text(
                                      data['name'],
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color:
                                        isCritical ? Colors.red : Colors.green,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    isCritical ? "خطر ⚠️" : "مستقر",
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 10),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // جسم الشاشة (الأرقام)
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                // نبضات القلب
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text("HEART RATE",
                                        style: TextStyle(
                                            color: Colors.green, fontSize: 10)),
                                    Text(
                                      "${data['bpm']}",
                                      style: const TextStyle(
                                        color: Colors.greenAccent,
                                        fontSize: 36,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: 'Courier', // خط رقمي
                                      ),
                                    ),
                                    const Text("BPM",
                                        style: TextStyle(
                                            color: Colors.grey, fontSize: 10)),
                                  ],
                                ),
                                Container(
                                    width: 1,
                                    color: Colors.grey.shade800,
                                    height: 60),
                                // الأكسجين
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text("OXYGEN",
                                        style: TextStyle(
                                            color: Colors.blue, fontSize: 10)),
                                    Text(
                                      "${data['spo2']}",
                                      style: TextStyle(
                                        color: isCritical
                                            ? Colors.red
                                            : Colors.blueAccent,
                                        fontSize: 36,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: 'Courier',
                                      ),
                                    ),
                                    const Text("% SpO2",
                                        style: TextStyle(
                                            color: Colors.grey, fontSize: 10)),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          // أزرار التحكم السفلية
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.grey.shade800,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 8),
                                    ),
                                    onPressed: () => _updateVitalsDialog(doc),
                                    icon: const Icon(
                                        Icons.settings_input_component,
                                        size: 16),
                                    label: const Text("تحديث"),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          Colors.red.shade900.withOpacity(0.5),
                                      foregroundColor: Colors.redAccent,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 8),
                                    ),
                                    onPressed: () =>
                                        _dischargePatient(doc.reference),
                                    icon:
                                        const Icon(Icons.exit_to_app, size: 16),
                                    label: const Text("خروج"),
                                  ),
                                ),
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
        ],
      ),
    );
  }
}
