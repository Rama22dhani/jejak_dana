import 'package:flutter/material.dart';
import 'package:jejak_dana/pages/dashboard_page.dart';
import 'package:jejak_dana/pages/add_transaction_page.dart';
import 'package:jejak_dana/pages/transaction_list_page.dart';
import 'package:jejak_dana/pages/profile_page.dart';
import 'package:jejak_dana/pages/report_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;

  // Daftar halaman yang akan ditampilkan di body
  static const List<Widget> _widgetOptions = <Widget>[
    DashboardPage(),
    TransactionListPage(),
    ReportPage(),
    ProfilePage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: _widgetOptions.elementAt(_selectedIndex)),
      // Tombol Aksi Terapung (FAB) di tengah
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Logika untuk menambah transaksi baru
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (context) {
              return Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                ),
                child: const AddTransactionPage(),
              );
            },
          );
        },
        backgroundColor: const Color(0xFF2A9D8F),
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, size: 32),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      // Bottom Navigation Bar
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(), // Bentuk melengkung untuk FAB
        notchMargin: 8.0,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              // Sisi Kiri
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildNavItem(Icons.home, 'Home', 0),
                  _buildNavItem(Icons.swap_horiz, 'Transaksi', 1),
                ],
              ),
              // Sisi Kanan
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildNavItem(Icons.bar_chart, 'Laporan', 2),
                  _buildNavItem(Icons.person, 'Akun', 3),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget helper untuk membuat item navigasi
  Widget _buildNavItem(IconData icon, String label, int index) {
    return MaterialButton(
      minWidth: 40,
      onPressed: () {
        _onItemTapped(index);
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: _selectedIndex == index
                ? const Color(0xFF2A9D8F)
                : Colors.grey,
          ),
          Text(
            label,
            style: TextStyle(
              color: _selectedIndex == index
                  ? const Color(0xFF2A9D8F)
                  : Colors.grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
