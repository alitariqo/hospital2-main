import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart' as intl;

class WeeklyPatientsChart extends StatelessWidget {
  const WeeklyPatientsChart({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('patients')
          .where('createdAt', isGreaterThan: DateTime.now().subtract(const Duration(days: 7)))
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        // معالجة البيانات
        Map<int, double> weeklyData = _processData(snapshot.data?.docs ?? []);
        
        // تحديد أقصى ارتفاع للرسم
        double maxY = weeklyData.values.isEmpty ? 5 : weeklyData.values.reduce(max) + 2;

        return BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: maxY,
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                tooltipBgColor: Colors.blueGrey,
                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                  return BarTooltipItem(
                    rod.toY.toInt().toString(),
                    const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  );
                },
              ),
            ),
            titlesData: FlTitlesData(
              show: true,
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) => _getBottomTitles(value, meta),
                  reservedSize: 30,
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 30,
                  interval: 1, // عرض الأرقام الصحيحة فقط
                  getTitlesWidget: (value, meta) {
                    return Text(value.toInt().toString(), style: const TextStyle(color: Colors.grey, fontSize: 10));
                  },
                ),
              ),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            borderData: FlBorderData(show: false),
            gridData: FlGridData(show: true, drawVerticalLine: false),
            barGroups: List.generate(7, (index) {
              return BarChartGroupData(
                x: index,
                barRods: [
                  BarChartRodData(
                    toY: weeklyData[index] ?? 0,
                    color: const Color(0xFF3A8FB7),
                    width: 20,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                  ),
                ],
              );
            }),
          ),
        );
      },
    );
  }

  Widget _getBottomTitles(double value, TitleMeta meta) {
    DateTime date = DateTime.now().subtract(Duration(days: 6 - value.toInt()));
    String day = intl.DateFormat('E', 'ar').format(date);
    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Text(day, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 12)),
    );
  }

  Map<int, double> _processData(List<QueryDocumentSnapshot> docs) {
    Map<int, double> data = {0: 0, 1: 0, 2: 0, 3: 0, 4: 0, 5: 0, 6: 0};
    DateTime now = DateTime.now();
    for (var doc in docs) {
      final Timestamp? timestamp = doc['createdAt'] as Timestamp?;
      if (timestamp != null) {
        int diff = now.difference(timestamp.toDate()).inDays;
        if (diff >= 0 && diff < 7) {
          data[6 - diff] = (data[6 - diff] ?? 0) + 1;
        }
      }
    }
    return data;
  }
  
  double max(double a, double b) => a > b ? a : b;
}