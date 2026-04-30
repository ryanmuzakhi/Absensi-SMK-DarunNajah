import 'package:flutter/material.dart';
import '../../widgets/common_header.dart';
import '../guru/absensi_guru_menu.dart';
import '../siswa/absensi_siswa_form.dart';

class HomePage extends StatelessWidget {
  final String userName;
  const HomePage({super.key, required this.userName});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: Column(
        children: [
          CommonHeader(userName: userName),
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    const SizedBox(height: 30),
                    _buildMenuCard(
                      context,
                      "Absensi Guru",
                      "assets/gambar2.jpeg",
                      () => Navigator.push(context, MaterialPageRoute(builder: (c) => AbsensiGuruMenu(userName: userName))),
                    ),
                    const SizedBox(height: 20),
                    _buildMenuCard(
                      context,
                      "Absensi Siswa",
                      "assets/gambar1.jpeg",
                      () => Navigator.push(context, MaterialPageRoute(builder: (c) => AbsensiSiswaForm(userName: userName))),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, String title, String imgPath, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 140,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          image: DecorationImage(image: AssetImage(imgPath), fit: BoxFit.cover),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)],
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            color: Colors.black.withValues(alpha: 0.3),
          ),
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.only(left: 20),
          child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}
