import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CategoryManagementPage extends StatefulWidget {
  const CategoryManagementPage({super.key});

  @override
  State<CategoryManagementPage> createState() => _CategoryManagementPageState();
}

class _CategoryManagementPageState extends State<CategoryManagementPage> {
  final String? userId = FirebaseAuth.instance.currentUser?.uid;

  // Fungsi untuk menampilkan dialog tambah/edit
  void _showCategoryDialog({DocumentSnapshot? categoryDoc}) {
    final TextEditingController nameController = TextEditingController(
      text: categoryDoc != null ? categoryDoc['name'] : '',
    );
    String selectedType = categoryDoc != null ? categoryDoc['type'] : 'expense';

    showDialog(
      context: context,
      builder: (context) {
        // Gunakan StatefulWidgetBuilder agar dropdown di dalam dialog bisa update
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                categoryDoc == null ? 'Tambah Kategori' : 'Edit Kategori',
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Kategori',
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: selectedType,
                    items: const [
                      DropdownMenuItem(
                        value: 'expense',
                        child: Text('Pengeluaran'),
                      ),
                      DropdownMenuItem(
                        value: 'income',
                        child: Text('Pemasukan'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() {
                          selectedType = value;
                        });
                      }
                    },
                    decoration: const InputDecoration(
                      labelText: 'Jenis Kategori',
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  child: const Text('Batal'),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                ElevatedButton(
                  child: const Text('Simpan'),
                  onPressed: () {
                    if (nameController.text.isNotEmpty && userId != null) {
                      final categoriesRef = FirebaseFirestore.instance
                          .collection('users')
                          .doc(userId)
                          .collection('categories');
                      if (categoryDoc == null) {
                        categoriesRef.add({
                          'name': nameController.text.trim(),
                          'type': selectedType,
                        });
                      } else {
                        categoriesRef.doc(categoryDoc.id).update({
                          'name': nameController.text.trim(),
                          'type': selectedType,
                        });
                      }
                      Navigator.of(context).pop();
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (userId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Manajemen Kategori')),
        body: const Center(child: Text('Pengguna tidak ditemukan.')),
      );
    }
    final categoriesRef = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('categories');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Kategori'),
        backgroundColor: const Color(0xFF2A9D8F),
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: categoriesRef.orderBy('name').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('Belum ada kategori.'));
          }

          final categories = snapshot.data!.docs;

          return ListView.builder(
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              final isExpense = category['type'] == 'expense';
              return ListTile(
                title: Text(category['name']),
                subtitle: Text(
                  isExpense ? 'Pengeluaran' : 'Pemasukan',
                  style: TextStyle(
                    color: isExpense ? Colors.red : Colors.green,
                    fontSize: 12,
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () =>
                          _showCategoryDialog(categoryDoc: category),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => categoriesRef.doc(category.id).delete(),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCategoryDialog,
        backgroundColor: const Color(0xFF2A9D8F),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
