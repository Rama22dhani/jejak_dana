import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddTransactionPage extends StatefulWidget {
  // Parameter opsional untuk menerima data transaksi yang akan diedit
  final DocumentSnapshot? transactionDoc;

  const AddTransactionPage({super.key, this.transactionDoc});

  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage> {
  int _selectedTransactionType = 0; // 0: Pengeluaran, 1: Pemasukan
  DateTime _selectedDate = DateTime.now();
  String? _selectedCategory;

  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  // initState akan dipanggil saat halaman pertama kali dibuat
  @override
  void initState() {
    super.initState();
    // Jika ada data transaksi yang dikirim (mode edit), isi form dengan data tersebut
    if (widget.transactionDoc != null) {
      final data = widget.transactionDoc!.data() as Map<String, dynamic>;

      _amountController.text = data['amount'].toString();
      _descriptionController.text = data['description'] ?? '';
      _selectedCategory = data['category'];
      _selectedDate = (data['date'] as Timestamp).toDate();
      _selectedTransactionType = data['type'] == 'income' ? 1 : 0;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final String categoryType = _selectedTransactionType == 0
        ? 'expense'
        : 'income';

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Judul dinamis: "Edit" atau "Tambah"
                Text(
                  widget.transactionDoc == null
                      ? 'Tambah Transaksi'
                      : 'Edit Transaksi',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // --- BAGIAN UI YANG DILENGKAPI ---
            Row(
              children: [
                Expanded(child: _buildTypeSelector('Pengeluaran', 0)),
                const SizedBox(width: 16),
                Expanded(child: _buildTypeSelector('Pemasukan', 1)),
              ],
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                labelText: 'Jumlah',
                prefixText: 'Rp ',
                labelStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.normal,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 24),
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(user?.uid)
                  .collection('categories')
                  .where('type', isEqualTo: categoryType)
                  .orderBy('name')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                var categories = snapshot.data!.docs.map((doc) {
                  return DropdownMenuItem<String>(
                    value: doc['name'],
                    child: Text(doc['name']),
                  );
                }).toList();

                return DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  items: categories,
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedCategory = newValue;
                    });
                  },
                  decoration: InputDecoration(
                    labelText: 'Kategori',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  hint: const Text('Pilih Kategori'),
                );
              },
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: 'Deskripsi (Opsional)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 24),
            InkWell(
              onTap: () => _selectDate(context),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 12,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(DateFormat('d MMMM yyyy').format(_selectedDate)),
                    const Icon(Icons.calendar_today),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // --- BATAS BAGIAN UI ---
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  // Validasi form
                  if (user == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Pengguna tidak ditemukan!'),
                      ),
                    );
                    return;
                  }
                  final amount = double.tryParse(_amountController.text) ?? 0;
                  if (amount <= 0 || _selectedCategory == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Jumlah dan Kategori wajib diisi!'),
                      ),
                    );
                    return;
                  }

                  final transactionData = {
                    'type': _selectedTransactionType == 0
                        ? 'expense'
                        : 'income',
                    'amount': amount,
                    'category': _selectedCategory,
                    'description': _descriptionController.text.trim(),
                    'date': Timestamp.fromDate(_selectedDate),
                  };

                  // --- LOGIKA UTAMA: UPDATE atau ADD ---
                  if (widget.transactionDoc == null) {
                    // Mode Tambah: Buat dokumen baru
                    await FirebaseFirestore.instance
                        .collection('users')
                        .doc(user.uid)
                        .collection('transactions')
                        .add(transactionData);
                  } else {
                    // Mode Edit: Update dokumen yang sudah ada
                    await FirebaseFirestore.instance
                        .collection('users')
                        .doc(user.uid)
                        .collection('transactions')
                        .doc(widget.transactionDoc!.id)
                        .update(transactionData);
                  }

                  if (mounted) {
                    Navigator.of(context).pop();
                  }
                },
                child: Text(
                  widget.transactionDoc == null
                      ? 'Simpan Transaksi'
                      : 'Update Transaksi',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeSelector(String title, int index) {
    bool isSelected = _selectedTransactionType == index;
    Color color = isSelected
        ? (_selectedTransactionType == 0 ? Colors.red : Colors.green)
        : Colors.grey.shade300;
    Color textColor = isSelected ? Colors.white : Colors.black87;

    return GestureDetector(
      onTap: () {
        // Jangan biarkan pengguna mengubah tipe transaksi saat mode edit
        if (widget.transactionDoc == null) {
          setState(() {
            _selectedTransactionType = index;
            _selectedCategory = null; // Reset pilihan kategori saat tipe diubah
          });
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
}
