import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import 'package:jejak_dana/pages/add_transaction_page.dart';

// Enum untuk opsi filter
enum FilterOption { month, all }

class TransactionListPage extends StatefulWidget {
  const TransactionListPage({super.key});

  @override
  State<TransactionListPage> createState() => _TransactionListPageState();
}

class _TransactionListPageState extends State<TransactionListPage> {
  String _searchQuery = '';
  FilterOption _selectedFilter = FilterOption.all;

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
      appBar: AppBar(
        title: const Text('Riwayat Transaksi'),
        backgroundColor: const Color(0xFF2A9D8F),
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<FilterOption>(
            onSelected: (FilterOption result) {
              setState(() {
                _selectedFilter = result;
              });
            },
            itemBuilder: (BuildContext context) =>
                <PopupMenuEntry<FilterOption>>[
                  const PopupMenuItem<FilterOption>(
                    value: FilterOption.month,
                    child: Text('Tampilkan Bulan Ini'),
                  ),
                  const PopupMenuItem<FilterOption>(
                    value: FilterOption.all,
                    child: Text('Tampilkan Semua'),
                  ),
                ],
            icon: const Icon(Icons.filter_list),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
              decoration: InputDecoration(
                labelText: 'Cari berdasarkan kategori...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(
            child: userId == null
                ? const Center(
                    child: Text("Silakan login untuk melihat transaksi."),
                  )
                : StreamBuilder<QuerySnapshot>(
                    stream: _buildStream(userId),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (snapshot.hasError) {
                        return Center(
                          child: Text('Terjadi error: ${snapshot.error}'),
                        );
                      }
                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return const Center(
                          child: Text('Tidak ada transaksi.'),
                        );
                      }

                      final filteredDocs = snapshot.data!.docs.where((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        final category =
                            (data['category'] as String?)?.toLowerCase() ?? '';
                        return category.contains(_searchQuery);
                      }).toList();

                      if (filteredDocs.isEmpty) {
                        return const Center(
                          child: Text('Tidak ada transaksi yang cocok.'),
                        );
                      }

                      return ListView.builder(
                        itemCount: filteredDocs.length,
                        itemBuilder: (context, index) {
                          final tx = filteredDocs[index];
                          final data = tx.data() as Map<String, dynamic>;
                          final bool isIncome = data['type'] == 'income';
                          final DateTime date = (data['date'] as Timestamp)
                              .toDate();

                          // --- PERBAIKAN DI SINI: BUNGKUS KEMBALI DENGAN SLIDABLE ---
                          return Slidable(
                            key: ValueKey(tx.id),
                            endActionPane: ActionPane(
                              motion: const StretchMotion(),
                              children: [
                                // Aksi Edit
                                SlidableAction(
                                  onPressed: (context) {
                                    showModalBottomSheet(
                                      context: context,
                                      isScrollControlled: true,
                                      builder: (context) => Padding(
                                        padding: EdgeInsets.only(
                                          bottom: MediaQuery.of(
                                            context,
                                          ).viewInsets.bottom,
                                        ),
                                        child: AddTransactionPage(
                                          transactionDoc: tx,
                                        ),
                                      ),
                                    );
                                  },
                                  backgroundColor: Colors.blue,
                                  foregroundColor: Colors.white,
                                  icon: Icons.edit,
                                  label: 'Edit',
                                ),
                                // Aksi Hapus
                                SlidableAction(
                                  onPressed: (context) {
                                    showDialog(
                                      context: context,
                                      builder: (BuildContext ctx) {
                                        return AlertDialog(
                                          title: const Text('Konfirmasi Hapus'),
                                          content: const Text(
                                            'Apakah Anda yakin ingin menghapus transaksi ini?',
                                          ),
                                          actions: [
                                            TextButton(
                                              child: const Text('Batal'),
                                              onPressed: () =>
                                                  Navigator.of(ctx).pop(),
                                            ),
                                            TextButton(
                                              child: const Text(
                                                'Hapus',
                                                style: TextStyle(
                                                  color: Colors.red,
                                                ),
                                              ),
                                              onPressed: () {
                                                FirebaseFirestore.instance
                                                    .collection('users')
                                                    .doc(userId)
                                                    .collection('transactions')
                                                    .doc(tx.id)
                                                    .delete();
                                                Navigator.of(ctx).pop();
                                              },
                                            ),
                                          ],
                                        );
                                      },
                                    );
                                  },
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                  icon: Icons.delete,
                                  label: 'Hapus',
                                ),
                              ],
                            ),
                            child: Card(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 6,
                              ),
                              child: ListTile(
                                leading: Icon(
                                  isIncome
                                      ? Icons.arrow_downward
                                      : Icons.arrow_upward,
                                  color: isIncome ? Colors.green : Colors.red,
                                ),
                                title: Text(
                                  data['category'] ?? 'Tanpa Kategori',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  DateFormat('d MMMM yyyy').format(date),
                                ),
                                trailing: Text(
                                  formatRupiah(data['amount'] ?? 0.0),
                                  style: TextStyle(
                                    color: isIncome ? Colors.green : Colors.red,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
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
    );
  }

  Stream<QuerySnapshot> _buildStream(String userId) {
    // ... (Fungsi ini tidak berubah)
    Query query = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('transactions');

    if (_selectedFilter == FilterOption.month) {
      final now = DateTime.now();
      final startOfMonth = DateTime(now.year, now.month, 1);
      final endOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
      query = query
          .where('date', isGreaterThanOrEqualTo: startOfMonth)
          .where('date', isLessThanOrEqualTo: endOfMonth);
    }

    return query.orderBy('date', descending: true).snapshots();
  }
}
