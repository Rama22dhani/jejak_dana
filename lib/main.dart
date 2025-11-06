import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:jejak_dana/auth_gate.dart';

void main() async {
  // Memastikan Flutter siap sebelum menjalankan kode async
  WidgetsFlutterBinding.ensureInitialized();
  // Inisialisasi Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Inisialisasi format tanggal untuk bahasa Indonesia
  await initializeDateFormatting('id_ID', null);

  runApp(const JejakDanaApp());
}

class JejakDanaApp extends StatelessWidget {
  const JejakDanaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jejak Dana',
      debugShowCheckedModeBanner: false, // Menghilangkan banner debug
      theme: ThemeData(
        // Menentukan tema utama aplikasi
        primaryColor: const Color(0xFF2A9D8F), // Warna primer (Hijau Tua)
        scaffoldBackgroundColor: Colors.white, // Background putih bersih
        fontFamily:
            'Poppins', // Pastikan sudah menambahkan font Poppins di pubspec.yaml
        // Tema untuk Tombol
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2A9D8F), // Default background
            foregroundColor: Colors.white, // Warna teks tombol
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        // Tema untuk Input Field
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white, // Background field putih
          contentPadding: const EdgeInsets.symmetric(
            vertical: 12,
            horizontal: 16,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color(0xFFCED4DA),
              width: 1,
            ), // Border abu muda
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: const Color(0xFF2A9D8F),
              width: 2,
            ), // Border hijau saat fokus
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.red, width: 1),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.red, width: 2),
          ),
          hintStyle: const TextStyle(
            color: Color(0xFFCED4DA),
          ), // Placeholder abu muda
          prefixIconColor: const Color(0xFF2A9D8F), // Warna ikon prefix
          suffixIconColor: const Color(0xFFCED4DA), // Warna ikon suffix
        ),
      ),
      // GANTI HALAMAN HOME DARI LOGINPAGE MENJADI AUTHGATE
      home: const AuthGate(),
    );
  }
}
