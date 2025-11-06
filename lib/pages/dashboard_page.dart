import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:jejak_dana/pages/profile_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  String formatRupiah(double amount) {
    final format = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return format.format(amount);
  }

  @override
  Widget build(BuildContext context) {
    final String? userId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2A9D8F),
        elevation: 0,
        title: FutureBuilder<DocumentSnapshot>(
          // <-- FUTUREBUILDER UNTUK NAMA PENGGUNA
          future:
              FirebaseFirestore.instance.collection('users').doc(userId).get(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Text(
                'Jejak Dana',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              );
            }
            if (snapshot.hasError) {
              return const Text(
                'Jejak Dana',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              );
            }
            if (!snapshot.hasData || !snapshot.data!.exists) {
              return const Text(
                'Jejak Dana',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              );
            }

            final userData = snapshot.data!.data() as Map<String, dynamic>;
            final userName =
                userData['fullName'] ?? 'Pengguna'; // Ambil nama lengkap

            return Row(
              // <-- MENGGUNAKAN ROW AGAR BISA ADA NAMA DAN JUDUL
              children: [
                const Text(
                  'Hai, ',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
                Expanded(
                  // Agar nama panjang tidak keluar batas
                  child: Text(
                    userName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                    overflow:
                        TextOverflow.ellipsis, // Jika nama terlalu panjang
                  ),
                ),
              ],
            );
          },
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: IconButton(
              onPressed: () {
                // <-- NAVIGASI KE PROFILE PAGE SAAT IKON DIKLIK
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProfilePage()),
                );
              },
              icon: const CircleAvatar(
                radius: 18,
                backgroundColor: Colors.white,
                child: Icon(Icons.person, color: Color(0xFF2A9D8F), size: 24),
              ),
            ),
          ),
        ],
      ),
      body: userId == null
          ? const Center(child: Text("Silakan login."))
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
                  return buildDashboardContent(context, 0, 0, 0, {}, []);
                }

                // --- LOGIKA PERHITUNGAN DATA ---
                final transactions = snapshot.data!.docs;
                double totalSaldo = 0;
                double pemasukanBulanIni = 0;
                double pengeluaranBulanIni = 0;
                Map<String, double> categoryData = {};

                final now = DateTime.now();
                final startOfMonth = DateTime(now.year, now.month, 1);

                for (var doc in transactions) {
                  final data = doc.data() as Map<String, dynamic>;
                  final amount = (data['amount'] ?? 0.0).toDouble();
                  final type = data['type'] as String;

                  if (type == 'income') {
                    totalSaldo += amount;
                  } else {
                    totalSaldo -= amount;
                  }

                  final date = (data['date'] as Timestamp).toDate();
                  if (date.isAfter(startOfMonth)) {
                    if (type == 'income') {
                      pemasukanBulanIni += amount;
                    } else {
                      pengeluaranBulanIni += amount;
                      final category = data['category'] as String;
                      categoryData.update(
                        category,
                        (value) => value + amount,
                        ifAbsent: () => amount,
                      );
                    }
                  }
                }

                transactions.sort((a, b) {
                  final dateA = (a['date'] as Timestamp).toDate();
                  final dateB = (b['date'] as Timestamp).toDate();
                  return dateB.compareTo(dateA);
                });

                final recentTransactions = transactions.take(3).toList();

                return buildDashboardContent(
                  context,
                  totalSaldo,
                  pemasukanBulanIni,
                  pengeluaranBulanIni,
                  categoryData,
                  recentTransactions,
                );
              },
            ),
    );
  }

  Widget buildDashboardContent(
    BuildContext context,
    double totalSaldo,
    double pemasukan,
    double pengeluaran,
    Map<String, double> categoryData,
    List<QueryDocumentSnapshot> recentTransactions,
  ) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSaldoCard(totalSaldo),
            const SizedBox(height: 24),
            _buildRingkasanCard(pemasukan, pengeluaran, categoryData),
            const SizedBox(height: 24),
            const Text(
              'Transaksi Terkait',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF212529),
              ),
            ),
            const SizedBox(height: 16),
            _buildTransaksiList(recentTransactions),
          ],
        ),
      ),
    );
  }

  Widget _buildSaldoCard(double totalSaldo) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: EdgeInsets.zero,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Saldo Total',
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              formatRupiah(totalSaldo),
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF212529),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRingkasanCard(
    double pemasukan,
    double pengeluaran,
    Map<String, double> categoryData,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: EdgeInsets.zero,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ringkasan Bulan Ini',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF212529),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pemasukan:',
                        style: TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                      Text(
                        formatRupiah(pemasukan),
                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Pengeluaran',
                        style: TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                      Text(
                        formatRupiah(pengeluaran),
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(flex: 2, child: _buildCategoryChart(categoryData)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChart(Map<String, double> categoryData) {
    if (categoryData.isEmpty) {
      return const Center(
        child: Text(
          "Belum ada pengeluaran bulan ini.",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
      );
    }

    final pieChartSections = categoryData.entries.map((entry) {
      return PieChartSectionData(
        color: _getColorForCategory(entry.key),
        value: entry.value,
        title: '',
        radius: 20,
      );
    }).toList();

    return Column(
      children: [
        SizedBox(
          width: 90,
          height: 90,
          child: PieChart(
            PieChartData(
              sections: pieChartSections,
              borderData: FlBorderData(show: false),
              sectionsSpace: 2,
              centerSpaceRadius: 25,
            ),
          ),
        ),
        const SizedBox(height: 12),
        ...categoryData.entries
            .map(
              (entry) =>
                  _buildLegend(_getColorForCategory(entry.key), entry.key),
            )
            .toList(),
      ],
    );
  }

  Widget _buildLegend(Color color, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(width: 8, height: 8, color: color),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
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
        return Colors.grey.shade400;
    }
  }

  Widget _buildTransaksiList(List<QueryDocumentSnapshot> transactions) {
    if (transactions.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Center(child: Text("Belum ada transaksi.")),
        ),
      );
    }
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: EdgeInsets.zero,
      child: Column(
        children: transactions.map((tx) {
          final data = tx.data() as Map<String, dynamic>;
          final bool isIncome = data['type'] == 'income';
          return ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF2A9D8F).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                color: const Color(0xFF2A9D8F),
                size: 24,
              ),
            ),
            title: Text(
              data['category'],
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              data['description'] ?? '',
              style: const TextStyle(color: Colors.grey),
            ),
            trailing: Text(
              formatRupiah(data['amount']),
              style: TextStyle(
                color: isIncome ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
