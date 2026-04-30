import 'package:flutter/material.dart';
import '../../services/api_services.dart';
import '../../widgets/common_header.dart';
import '../../widgets/custom_bottom_nav.dart';
import 'absen_guru_form.dart';
import 'absen_izin_form.dart';
import 'package:intl/intl.dart';

class AbsensiGuruMenu extends StatefulWidget {
  final String userName;
  const AbsensiGuruMenu({super.key, required this.userName});

  @override
  State<AbsensiGuruMenu> createState() => _AbsensiGuruMenuState();
}

class _AbsensiGuruMenuState extends State<AbsensiGuruMenu> {
  Map<String, dynamic>? config;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    final res = await ApiService.getPresensiConfig();
    if (mounted) {
      setState(() {
        config = res['data'];
        isLoading = false;
      });
    }
  }

  bool _isTimeInRange(String? start, String? end) {
    if (start == null || end == null) return false;
    
    DateTime now = DateTime.now();
    DateFormat format = DateFormat("HH:mm");
    
    DateTime startTime = format.parse(start);
    DateTime endTime = format.parse(end);
    
    // Set tanggal yang sama agar hanya membandingkan jam
    startTime = DateTime(now.year, now.month, now.day, startTime.hour, startTime.minute);
    endTime = DateTime(now.year, now.month, now.day, endTime.hour, endTime.minute);

    return now.isAfter(startTime) && now.isBefore(endTime);
  }

  @override
  Widget build(BuildContext context) {
    bool bolehMasuk = _isTimeInRange(config?['start_masuk'], config?['end_masuk']);
    bool bolehPulang = _isTimeInRange(config?['start_pulang'], config?['end_pulang']);

    return Scaffold(
      body: Column(
        children: [
          CommonHeader(userName: widget.userName),
          Expanded(
            child: isLoading 
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    _buildImageMenu(
                      "Absensi Masuk", 
                      "assets/gambar5.jpeg", 
                      enabled: bolehMasuk,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => AbsenGuruForm(userName: widget.userName, type: "Masuk"))),
                      subtitle: bolehMasuk ? "Tersedia" : "Diluar Jam Masuk (${config?['start_masuk']} - ${config?['end_masuk']})"
                    ),
                    _buildImageMenu(
                      "Absensi Pulang", 
                      "assets/gambar4.jpeg", 
                      enabled: bolehPulang,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => AbsenGuruForm(userName: widget.userName, type: "Keluar"))),
                      subtitle: bolehPulang ? "Tersedia" : "Diluar Jam Pulang (${config?['start_pulang']} - ${config?['end_pulang']})"
                    ),
                    _buildImageMenu(
                      "Perizinan", 
                      "assets/gambar3.jpeg", 
                      enabled: true,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => AbsenIzinForm(userName: widget.userName))),
                      subtitle: "Izin / Sakit"
                    ),
                  ],
                ),
          ),
        ],
      ),
      bottomNavigationBar: CustomBottomNav(currentIndex: 0, userName: widget.userName),
    );
  }

  Widget _buildImageMenu(String title, String imgPath, {required bool enabled, required VoidCallback onTap, String? subtitle}) {
    return GestureDetector(
      onTap: enabled ? onTap : () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Menu $title sedang tidak aktif"), backgroundColor: Colors.orange)
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        height: 120,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          image: DecorationImage(
            image: AssetImage(imgPath),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              enabled ? Colors.black.withValues(alpha: 0.4) : Colors.grey.withValues(alpha: 0.8), 
              BlendMode.darken
            ),
          ),
        ),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            if (subtitle != null)
              Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
