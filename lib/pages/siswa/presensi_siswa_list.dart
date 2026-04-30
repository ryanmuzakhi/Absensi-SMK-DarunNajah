import 'package:flutter/material.dart';
import '../../utils/constants.dart';
import '../home/history_page.dart';
import '../../services/api_services.dart';

class PresensiSiswaList extends StatefulWidget {
  final String userName;
  final String mapel;
  final int mapelId;
  final int kelasId;
  final String pengajar;

  const PresensiSiswaList({
    super.key, 
    required this.userName, 
    required this.mapel, 
    required this.mapelId,
    required this.kelasId,
    required this.pengajar
  });

  @override
  State<PresensiSiswaList> createState() => _PresensiSiswaListState();
}

class _PresensiSiswaListState extends State<PresensiSiswaList> {
  List<dynamic> siswaList = [];
  Map<int, String> attendance = {}; // key: siswa_id, value: H/I/S/A
  bool isLoading = true;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    _fetchSiswa();
  }

  Future<void> _fetchSiswa() async {
    final data = await ApiService.getSiswa(widget.kelasId);
    if (mounted) {
      setState(() {
        siswaList = data;
        // Default semua hadir (H)
        for (var s in data) {
          attendance[s['id']] = 'H';
        }
        isLoading = false;
      });
    }
  }

  Future<void> _saveAbsensi() async {
    if (isSaving) return;
    setState(() => isSaving = true);

    List<Map<String, dynamic>> dataAbsensi = attendance.entries.map((e) => {
      "siswa_id": e.key,
      "status": e.value
    }).toList();

    final res = await ApiService.submitAbsensiSiswa(
      kelasId: widget.kelasId,
      mapelId: widget.mapelId,
      absensi: dataAbsensi
    );

    if (mounted) {
      setState(() => isSaving = false);
      if (res['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Absensi berhasil disimpan"), backgroundColor: Colors.green)
        );
        // Langsung pindah ke Riwayat
        Navigator.pushAndRemoveUntil(
          context, 
          MaterialPageRoute(builder: (c) => HistoryPage(userName: widget.userName)),
          (route) => route.isFirst
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal: ${res['message']}"), backgroundColor: Colors.red)
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _buildPresensiHeader(widget.mapel, widget.pengajar),
          Expanded(
            child: isLoading 
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    children: [
                      Container(
                        color: Colors.grey[100],
                        padding: const EdgeInsets.all(8),
                        child: const Row(
                          children: [
                            Expanded(flex: 3, child: Text("Nama", style: TextStyle(fontWeight: FontWeight.bold))),
                            Expanded(child: Text("H", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold))),
                            Expanded(child: Text("I", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold))),
                            Expanded(child: Text("S", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold))),
                            Expanded(child: Text("A", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold))),
                          ],
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          itemCount: siswaList.length,
                          itemBuilder: (c, i) {
                            final siswa = siswaList[i];
                            return _buildStudentRow(siswa['id'], siswa['nama'], i + 1);
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(child: ElevatedButton(onPressed: () => Navigator.pop(context), style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[400]), child: const Text("Kembali", style: TextStyle(color: Colors.white)))),
                          const SizedBox(width: 15),
                          Expanded(child: ElevatedButton(
                            onPressed: isSaving ? null : _saveAbsensi, 
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue), 
                            child: isSaving 
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Text("Simpan", style: TextStyle(color: Colors.white)))),
                        ],
                      )
                    ],
                  ),
                ),
          )
        ],
      ),
    );
  }

  Widget _buildPresensiHeader(String title, String teacher) {
    return Container(
      height: 180,
      width: double.infinity,
      decoration: const BoxDecoration(color: kPrimaryColor, borderRadius: BorderRadius.only(bottomLeft: Radius.circular(80), bottomRight: Radius.circular(80))),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          Text(teacher, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildStudentRow(int id, String name, int index) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey[300]!))),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text("$index. $name", style: const TextStyle(fontSize: 12))),
          _buildStatusIcon(id, 'H', Colors.green),
          _buildStatusIcon(id, 'I', Colors.blue),
          _buildStatusIcon(id, 'S', Colors.orange),
          _buildStatusIcon(id, 'A', Colors.red),
        ],
      ),
    );
  }

  Widget _buildStatusIcon(int studentId, String statusValue, Color color) {
    bool isSelected = attendance[studentId] == statusValue;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            attendance[studentId] = statusValue;
          });
        },
        child: Icon(
          isSelected ? Icons.check_box : Icons.check_box_outline_blank,
          size: 18,
          color: color,
        ),
      ),
    );
  }
}
