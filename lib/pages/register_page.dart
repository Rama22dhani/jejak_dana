import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:jejak_dana/main_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // Controller untuk mengambil input dari user
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  // State untuk visibilitas password
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  void dispose() {
    // Selalu dispose controller setelah tidak digunakan untuk menghindari memory leak
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // --- FUNGSI BARU UNTUK MEMBUAT KATEGORI DEFAULT ---
  Future<void> _createDefaultCategories(String userId) async {
    // Daftar Kategori Pemasukan Default
    final List<Map<String, String>> defaultIncomeCategories = [
      {'name': 'Gaji', 'type': 'income'},
      {'name': 'Bonus', 'type': 'income'},
      {'name': 'Tunjangan', 'type': 'income'},
      {'name': 'Hadiah', 'type': 'income'},
      {'name': 'Lainnya', 'type': 'income'},
    ];

    // Daftar Kategori Pengeluaran Default
    final List<Map<String, String>> defaultExpenseCategories = [
      {'name': 'Makanan', 'type': 'expense'},
      {'name': 'Transportasi', 'type': 'expense'},
      {'name': 'Tagihan', 'type': 'expense'},
      {'name': 'Belanja', 'type': 'expense'},
      {'name': 'Hiburan', 'type': 'expense'},
      {'name': 'Kesehatan', 'type': 'expense'},
      {'name': 'Pendidikan', 'type': 'expense'},
      {'name': 'Lainnya', 'type': 'expense'},
    ];

    final categoriesRef = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('categories');

    // Gunakan batch write untuk efisiensi (menulis semua data sekaligus)
    final batch = FirebaseFirestore.instance.batch();

    for (var category in defaultIncomeCategories) {
      final docRef = categoriesRef.doc(); // Buat dokumen baru dengan ID acak
      batch.set(docRef, category);
    }

    for (var category in defaultExpenseCategories) {
      final docRef = categoriesRef.doc(); // Buat dokumen baru dengan ID acak
      batch.set(docRef, category);
    }

    // Kirim semua operasi tulis ke Firestore
    await batch.commit();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF212529)),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  'Buat Akun Baru',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF212529),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Mulai Kelola Keuanganmu!',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                const SizedBox(height: 48),

                // --- FORM NAMA LENGKAP ---
                _buildTextField(
                  label: 'Nama Lengkap',
                  hint: 'Masukkan nama lengkap Anda',
                  icon: Icons.person_outline,
                  controller: _nameController,
                ),
                const SizedBox(height: 24),

                // --- FORM EMAIL ---
                _buildTextField(
                  label: 'Email',
                  hint: 'Masukkan email Anda',
                  icon: Icons.email_outlined,
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 24),

                // --- FORM KATA SANDI ---
                _buildPasswordField(
                  label: 'Kata Sandi',
                  hint: 'Buat kata sandi Anda',
                  controller: _passwordController,
                  isVisible: _isPasswordVisible,
                  onToggleVisibility: () {
                    setState(() => _isPasswordVisible = !_isPasswordVisible);
                  },
                ),
                const SizedBox(height: 24),

                // --- FORM KONFIRMASI KATA SANDI ---
                _buildPasswordField(
                  label: 'Konfirmasi Kata Sandi',
                  hint: 'Ulangi kata sandi Anda',
                  controller: _confirmPasswordController,
                  isVisible: _isConfirmPasswordVisible,
                  onToggleVisibility: () {
                    setState(
                      () => _isConfirmPasswordVisible =
                          !_isConfirmPasswordVisible,
                    );
                  },
                ),
                const SizedBox(height: 48),

                // --- TOMBOL DAFTAR ---
                Container(
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2A9D8F), Color(0xFF2BB7A9)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                  ),
                  child: ElevatedButton(
                    onPressed: () async {
                      // Logika Registrasi Firebase
                      if (_passwordController.text !=
                          _confirmPasswordController.text) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Password tidak cocok!'),
                          ),
                        );
                        return;
                      }
                      try {
                        final UserCredential userCredential = await FirebaseAuth
                            .instance
                            .createUserWithEmailAndPassword(
                          email: _emailController.text.trim(),
                          password: _passwordController.text.trim(),
                        );

                        final User? user = userCredential.user;

                        if (user != null) {
                          // Simpan data pengguna ke Firestore
                          await FirebaseFirestore.instance
                              .collection('users')
                              .doc(user.uid)
                              .set({
                            'fullName': _nameController.text.trim(),
                            'email': user.email,
                            'createdAt': Timestamp.now(),
                          });

                          // --- PEMANGGILAN FUNGSI BARU ---
                          // Setelah user dibuat, buatkan kategori default untuknya
                          await _createDefaultCategories(user.uid);

                          if (mounted) {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const MainPage(),
                              ),
                            );
                          }
                        }
                      } on FirebaseAuthException catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Gagal Mendaftar: ${e.message}'),
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                    ),
                    child: const Text(
                      'DAFTAR',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 48),

                // --- LINK KE HALAMAN LOGIN ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Sudah punya akun?',
                      style: TextStyle(color: Color(0xFF212529)),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text(
                        'Masuk di sini',
                        style: TextStyle(
                          color: Color(0xFF2A9D8F),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Widget helper untuk TextField biasa
  Widget _buildTextField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Color(0xFF212529),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          decoration: InputDecoration(hintText: hint, prefixIcon: Icon(icon)),
          keyboardType: keyboardType,
        ),
      ],
    );
  }

  // Widget helper untuk TextField Kata Sandi
  Widget _buildPasswordField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required bool isVisible,
    required VoidCallback onToggleVisibility,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Color(0xFF212529),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: !isVisible,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              icon: Icon(isVisible ? Icons.visibility_off : Icons.visibility),
              onPressed: onToggleVisibility,
            ),
          ),
        ),
      ],
    );
  }
}
