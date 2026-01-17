import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PdfService {
  // دالة مساعدة لتجهيز الخط وتفادي الأخطاء
  static Future<pw.Font> _getFont() async {
    try {
      return await PdfGoogleFonts.tajawalMedium();
    } catch (e) {
      // في حالة فشل تحميل الخط (عدم وجود انترنت)، نستخدم الخط الافتراضي
      return pw.Font.courier();
    }
  }

  // --- تقرير الأطباء ---
  static Future<void> generateDoctorsReport(
    List<QueryDocumentSnapshot> docs,
  ) async {
    final pdf = pw.Document();
    final font = await _getFont();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        textDirection: pw.TextDirection.rtl,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildHeader(font, "تقرير الكادر الطبي"),
              pw.SizedBox(height: 20),

              pw.TableHelper.fromTextArray(
                headers: ['الاسم', 'التخصص', 'العمر'],
                data: docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return [
                    data['name']?.toString() ?? 'غير محدد',
                    data['specialty']?.toString() ?? '-',
                    data['age']?.toString() ?? '0',
                  ];
                }).toList(),
                border: pw.TableBorder.all(color: PdfColors.grey300),
                headerStyle: pw.TextStyle(
                  font: font,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                ),
                headerDecoration: const pw.BoxDecoration(
                  color: PdfColors.blue700,
                ),
                cellStyle: pw.TextStyle(font: font, fontSize: 10),
                cellAlignment: pw.Alignment.centerRight,
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  // --- تقرير المرضى ---
  static Future<void> generatePatientsReport(
    List<QueryDocumentSnapshot> docs,
  ) async {
    final pdf = pw.Document();
    final font = await _getFont();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        textDirection: pw.TextDirection.rtl,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildHeader(font, "تقرير سجل المرضى"),
              pw.SizedBox(height: 20),

              pw.TableHelper.fromTextArray(
                headers: [
                  'اسم المريض',
                  'العمر',
                  'الحالة الصحية',
                  'تاريخ التسجيل',
                ],
                data: docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;

                  // معالجة التاريخ
                  String dateStr = '-';
                  if (data['createdAt'] != null &&
                      data['createdAt'] is Timestamp) {
                    dateStr = (data['createdAt'] as Timestamp)
                        .toDate()
                        .toString()
                        .split(' ')[0];
                  }

                  return [
                    data['name']?.toString() ?? 'مجهول',
                    data['age']?.toString() ?? '0',
                    data['illness']?.toString() ?? '-',
                    dateStr,
                  ];
                }).toList(),
                border: pw.TableBorder.all(color: PdfColors.grey300),
                headerStyle: pw.TextStyle(
                  font: font,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                ),
                headerDecoration: const pw.BoxDecoration(
                  color: PdfColors.blueGrey700,
                ),
                cellStyle: pw.TextStyle(font: font, fontSize: 10),
                cellAlignment: pw.Alignment.centerRight,
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  // --- تصميم رأس الصفحة ---
  static pw.Widget _buildHeader(pw.Font font, String title) {
    return pw.Column(
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              "مستشفى المسيب العام",
              style: pw.TextStyle(
                font: font,
                fontSize: 14,
                color: PdfColors.grey700,
              ),
            ),
            pw.Text(
              title,
              style: pw.TextStyle(
                font: font,
                fontSize: 20,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.blue900,
              ),
            ),
          ],
        ),
        pw.Divider(thickness: 2, color: PdfColors.blue900),
      ],
    );
  }

  // --- تقرير مختبر (فحص فردي) ---
  static Future<void> generateSingleLabReport(Map<String, dynamic> data) async {
    final pdf = pw.Document();
    final font = await _getFont();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5, // حجم أصغر للوصفات
        textDirection: pw.TextDirection.rtl,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildHeader(font, "نتيجة فحص مختبري"),
              pw.SizedBox(height: 30),

              // بيانات المريض
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey400),
                  borderRadius: const pw.BorderRadius.all(
                    pw.Radius.circular(8),
                  ),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      "اسم المريض: ${data['patientName'] ?? 'غير محدد'}",
                      style: pw.TextStyle(font: font, fontSize: 14),
                    ),
                    pw.SizedBox(height: 5),
                    pw.Text(
                      "اسم الفحص/التحليل: ${data['testName'] ?? data['testType'] ?? '-'}",
                      style: pw.TextStyle(
                        font: font,
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 5),
                    pw.Text(
                      "التاريخ: ${DateTime.now().toString().split(' ')[0]}",
                      style: pw.TextStyle(
                        font: font,
                        fontSize: 12,
                        color: PdfColors.grey700,
                      ),
                    ),
                  ],
                ),
              ),

              pw.SizedBox(height: 20),
              pw.Text(
                "النتيجة:",
                style: pw.TextStyle(
                  font: font,
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                  decoration: pw.TextDecoration.underline,
                ),
              ),
              pw.SizedBox(height: 10),

              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(15),
                color: PdfColors.grey100,
                child: pw.Text(
                  "${data['result'] ?? 'لا توجد نتيجة'}",
                  style: pw.TextStyle(
                    font: font,
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blue900,
                  ),
                ),
              ),

              pw.Spacer(),
              pw.Divider(),
              pw.Center(
                child: pw.Text(
                  "مختبر مستشفى المسيب العام",
                  style: pw.TextStyle(
                    font: font,
                    fontSize: 10,
                    color: PdfColors.grey600,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }
}
