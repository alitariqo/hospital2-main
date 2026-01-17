import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AddEmployeePage extends StatefulWidget {
  const AddEmployeePage({super.key});

  @override
  State<AddEmployeePage> createState() => _AddEmployeePageState();
}

class _AddEmployeePageState extends State<AddEmployeePage> {
  final TextEditingController nameC = TextEditingController();
  final TextEditingController deptC = TextEditingController();

  // متغيرات الحساب
  DateTime? hireDate;
  String selectedJobRole = 'إداري';
  String selectedEducation = 'بكالوريوس';
  bool isMarried = false;
  final TextEditingController childrenC = TextEditingController(text: '0');

  // القوائم
  final List<String> jobRoles = [
    "طبيب أخصائي",
    "طبيب مقيم",
    "صيدلي",
    "ممرض جامعي",
    "تقني تحليلات",
    "تقني تخدير",
    "معاون مختبري",
    "إداري",
    "فني",
  ];

  final List<String> educationLevels = [
    "دكتوراه",
    "ماجستير",
    "بكالوريوس",
    "دبلوم",
    "إعدادية",
  ];

  // الألوان
  final Color mainColor = const Color(0xFF3A8FB7);

  // --- معادلة حساب الراتب العراقي التقريبي ---
  double _calculateSalary() {
    double baseSalary = 0;

    // 1. الراتب الاسمي حسب الشهادة
    switch (selectedEducation) {
      case 'دكتوراه':
        baseSalary = 900000;
        break;
      case 'ماجستير':
        baseSalary = 750000;
        break;
      case 'بكالوريوس':
        baseSalary = 600000;
        break;
      case 'دبلوم':
        baseSalary = 500000;
        break;
      default:
        baseSalary = 400000;
        break;
    }

    // 2. مخصصات الخطورة المهنية
    if (selectedJobRole.contains("طبيب")) {
      baseSalary += 500000; // مخصصات أطباء
    } else if (selectedJobRole.contains("تقني") ||
        selectedJobRole.contains("تحليلات")) {
      baseSalary += 250000; // مخصصات صحية
    }

    // 3. مخصصات الزوجية والأطفال
    if (isMarried) {
      baseSalary += 50000; // زوجية
      int kids = int.tryParse(childrenC.text) ?? 0;
      baseSalary += (kids * 10000); // 10 آلاف لكل طفل
    }

    return baseSalary;
  }

  Future<void> _saveEmployee() async {
    if (nameC.text.isEmpty || hireDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("يرجى إدخال الاسم وتاريخ المباشرة")),
      );
      return;
    }

    double totalSalary = _calculateSalary();

    try {
      await FirebaseFirestore.instance.collection('employees').add({
        'name': nameC.text,
        'role': selectedJobRole,
        'education': selectedEducation,
        'isMarried': isMarried,
        'children': int.tryParse(childrenC.text) ?? 0,
        'hireDate': Timestamp.fromDate(hireDate!),
        'salary': totalSalary, // حفظ الراتب المحسوب
        'createdAt': FieldValue.serverTimestamp(),
      });

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "تم حفظ الموظف براتب: ${NumberFormat('#,###').format(totalSalary)} د.ع",
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("خطأ: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "إضافة موظف جديد",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: mainColor,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSectionTitle("البيانات الشخصية"),
                TextField(
                  controller: nameC,
                  decoration: const InputDecoration(
                    labelText: "الاسم الثلاثي",
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),

                _buildDropdown(
                  "المسمى الوظيفي",
                  jobRoles,
                  selectedJobRole,
                  (v) => setState(() => selectedJobRole = v!),
                ),
                const SizedBox(height: 15),
                _buildDropdown(
                  "التحصيل الدراسي",
                  educationLevels,
                  selectedEducation,
                  (v) => setState(() => selectedEducation = v!),
                ),

                const SizedBox(height: 25),
                _buildSectionTitle("المخصصات الاجتماعية"),

                SwitchListTile(
                  title: const Text("متزوج؟"),
                  subtitle: const Text("إضافة مخصصات الزوجية"),
                  value: isMarried,
                  onChanged: (val) => setState(() => isMarried = val),
                  activeThumbColor: mainColor,
                ),

                if (isMarried)
                  TextField(
                    controller: childrenC,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "عدد الأطفال",
                      prefixIcon: Icon(Icons.child_care),
                      border: OutlineInputBorder(),
                    ),
                  ),

                const SizedBox(height: 25),
                _buildSectionTitle("تاريخ التعيين"),
                ListTile(
                  tileColor: Colors.grey.shade100,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  leading: const Icon(Icons.calendar_month, color: Colors.blue),
                  title: Text(
                    hireDate == null
                        ? "اضغط لاختيار التاريخ"
                        : DateFormat('yyyy-MM-dd').format(hireDate!),
                  ),
                  onTap: () async {
                    DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) setState(() => hireDate = picked);
                  },
                ),

                const SizedBox(height: 30),

                // عرض الراتب المتوقع قبل الحفظ
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.green),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "الراتب التقديري:",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        "${NumberFormat('#,###').format(_calculateSalary())} د.ع",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: mainColor,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: _saveEmployee,
                  child: const Text(
                    "حفظ البيانات",
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: TextStyle(
          color: mainColor,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );
  }

  Widget _buildDropdown(
    String label,
    List<String> items,
    String currentVal,
    Function(String?) onChanged,
  ) {
    return DropdownButtonFormField<String>(
      initialValue: currentVal,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items: items
          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
          .toList(),
      onChanged: onChanged,
    );
  }
}
