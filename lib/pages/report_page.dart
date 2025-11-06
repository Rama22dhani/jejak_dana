import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class ReportPage extends StatelessWidget {
  const ReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    final String? userId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Keuangan'),
        backgroundColor: const Color(0xFF2A9D8F),
        foregroundColor: Colors.white,
      ),
      body: userId == null
          ? const Center(child: Text("Silakan login untuk melihat laporan."))
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(userId)
                  .collection('transactions')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text('Tidak ada data untuk ditampilkan.'),
                  );
                }

                // --- 1. PROSES DATA UNTUK GRAFIK ---
                final transactions = snapshot.data!.docs;
                final now = DateTime.now();

                // Data untuk Pie Chart (Bulan Ini)
                final startOfMonth = DateTime(now.year, now.month, 1);
                Map<String, double> pieChartData = {};
                transactions.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final date = (data['date'] as Timestamp).toDate();
                  return data['type'] == 'expense' &&
                      date.isAfter(startOfMonth);
                }).forEach((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final category = data['category'] as String;
                  final amount = (data['amount'] ?? 0.0).toDouble();
                  pieChartData.update(
                    category,
                    (value) => value + amount,
                    ifAbsent: () => amount,
                  );
                });

                // Data untuk Bar Chart (6 Bulan Terakhir)
                Map<int, _MonthlySummary> barChartData = {};
                for (var i = 0; i < 6; i++) {
                  barChartData[i] = _MonthlySummary();
                }

                final sixMonthsAgo = DateTime(now.year, now.month - 5, 1);
                transactions.where((doc) {
                  final date = (doc['date'] as Timestamp).toDate();
                  return date.isAfter(sixMonthsAgo);
                }).forEach((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final date = (data['date'] as Timestamp).toDate();
                  final monthDiff =
                      (now.year - date.year) * 12 + now.month - date.month;

                  if (monthDiff >= 0 && monthDiff < 6) {
                    final index =
                        5 - monthDiff; // 5: bulan ini, 4: bulan lalu, dst.
                    if (data['type'] == 'income') {
                      barChartData[index]!.income +=
                          (data['amount'] ?? 0.0).toDouble();
                    } else {
                      barChartData[index]!.expense +=
                          (data['amount'] ?? 0.0).toDouble();
                    }
                  }
                });

                // --- 2. TAMPILKAN UI DENGAN GRAFIK ---
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pengeluaran Bulan Ini',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        height: 250,
                        child: _buildPieChart(pieChartData),
                      ),
                      const Divider(height: 48),
                      Text(
                        'Ringkasan 6 Bulan Terakhir',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        height: 300,
                        child: _buildBarChart(barChartData),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  // WIDGET UNTUK PIE CHART
  Widget _buildPieChart(Map<String, double> data) {
    if (data.isEmpty) {
      return const Center(child: Text('Tidak ada pengeluaran bulan ini.'));
    }
    final pieChartSections = data.entries.map((entry) {
      return PieChartSectionData(
        color: _getColorForCategory(entry.key),
        value: entry.value,
        title:
            '${entry.key}\n(${NumberFormat.compactCurrency(locale: 'id_ID', symbol: 'Rp').format(entry.value)})',
        radius: 80,
        titleStyle: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();

    return PieChart(
      PieChartData(
        sections: pieChartSections,
        borderData: FlBorderData(show: false),
        sectionsSpace: 2,
        centerSpaceRadius: 40,
      ),
    );
  }

  // WIDGET UNTUK BAR CHART
  Widget _buildBarChart(Map<int, _MonthlySummary> data) {
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: _getMaxY(data),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            tooltipRoundedRadius: 8,
            tooltipPadding: const EdgeInsets.all(8),
            tooltipMargin: 8,
            getTooltipColor: (_) => Colors.blueGrey,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final summary = data[group.x]!;
              final title = rodIndex == 0 ? 'Pemasukan' : 'Pengeluaran';
              final value = rodIndex == 0 ? summary.income : summary.expense;
              return BarTooltipItem(
                '$title\n',
                const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
                children: <TextSpan>[
                  TextSpan(
                    text: NumberFormat.compactCurrency(
                      locale: 'id_ID',
                      symbol: 'Rp',
                    ).format(value),
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final monthIndex = 5 - value.toInt();
                final month = DateFormat('MMM', 'id_ID').format(
                  DateTime(
                    DateTime.now().year,
                    DateTime.now().month - monthIndex,
                  ),
                );
                return Padding(
                  padding: const EdgeInsets.only(top: 6.0),
                  child: Text(month, style: const TextStyle(fontSize: 12)),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        barGroups: data.entries.map((entry) {
          final index = entry.key;
          final summary = entry.value;
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: summary.income,
                color: Colors.green,
                width: 15,
                borderRadius: const BorderRadius.all(Radius.circular(4)),
              ),
              BarChartRodData(
                toY: summary.expense,
                color: Colors.red,
                width: 15,
                borderRadius: const BorderRadius.all(Radius.circular(4)),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  // Helper untuk menentukan nilai Y tertinggi pada Bar Chart
  double _getMaxY(Map<int, _MonthlySummary> data) {
    double maxVal = 0;
    data.forEach((key, value) {
      if (value.income > maxVal) maxVal = value.income;
      if (value.expense > maxVal) maxVal = value.expense;
    });
    // Jika tidak ada data, kembalikan nilai default agar grafik tidak error
    if (maxVal == 0) return 100000;
    return maxVal * 1.2; // Beri sedikit ruang di atas
  }

  Color _getColorForCategory(String category) {
    switch (category) {
      case 'Makanan':
        return Colors.orange;
      case 'Transportasi':
        return Colors.blue;
      case 'Belanja':
        return Colors.green;
      case 'Tagihan':
        return Colors.red;
      case 'Hiburan':
        return Colors.purple;
      case 'Kesehatan':
        return Colors.pink;
      default:
        return Colors.grey;
    }
  }
}

// Class helper untuk menyimpan ringkasan bulanan
class _MonthlySummary {
  double income = 0.0;
  double expense = 0.0;
}
