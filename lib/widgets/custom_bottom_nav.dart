import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../pages/home/home_page.dart';
import '../pages/home/history_page.dart';
import '../pages/home/profile_page.dart';

class CustomBottomNav extends StatelessWidget {
  final int currentIndex;
  final String userName;
  const CustomBottomNav({super.key, required this.currentIndex, required this.userName});

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      selectedItemColor: Colors.white,
      unselectedItemColor: Colors.white70,
      backgroundColor: kPrimaryColor,
      type: BottomNavigationBarType.fixed,
      onTap: (i) {
        if (i == 0) {
          // Selalu kembali ke HomePage jika menekan Home, kecuali jika sudah di HomePage (yang bukan sub-halaman)
          // Kita gunakan pushAndRemoveUntil untuk membersihkan tumpukan navigasi agar tidak numpuk
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (c) => HomePage(userName: userName)),
            (route) => false,
          );
        }
        if (i == 1 && currentIndex != 1) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (c) => HistoryPage(userName: userName)),
          );
        }
        if (i == 2 && currentIndex != 2) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (c) => ProfilePage(userName: userName)),
          );
        }
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
        BottomNavigationBarItem(icon: Icon(Icons.history), label: "Riwayat"),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profil"),
      ],
    );
  }
}
