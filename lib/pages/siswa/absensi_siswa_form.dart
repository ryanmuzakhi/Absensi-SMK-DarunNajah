import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/api_services.dart';
import '../../widgets/custom_bottom_nav.dart';
import 'presensi_siswa_list.dart';

class AbsensiSiswaForm extends StatefulWidget {
  final String userName;
  const AbsensiSiswaForm({super.key, required this.userName});

  @override
  State<AbsensiSiswaForm> createState() => _AbsensiSiswaFormState();
}

class _AbsensiSiswaFormState extends State<AbsensiSiswaForm> {
  List<dynamic> mapelList = [];
  List<dynamic> kelasList = [];
  List<dynamic> jurusanList = [];

  String? selectedMapel;
  int? selectedMapelId;
  String? selectedKelas;
  int? selectedKelasId;
  String? selectedJurusan;
  int? selectedJurusanId;

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    setState(() => isLoading = true);
    final jurusan = await ApiService.getJurusan();
    final mapel = await ApiService.getMapel();
    
    if (mounted) {
      setState(() {
        jurusanList = jurusan;
        mapelList = mapel;
        isLoading = false;
      });
    }
  }

  Future<void> _loadKelas(int jurusanId) async {
    final kelas = await ApiService.getKelas(jurusanId);
    if (mounted) {
      setState(() {
        kelasList = kelas;
        selectedKelas = null;
        selectedKelasId = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          _buildSpecialHeader("Presensi Siswa"),
          Expanded(
            child: isLoading 
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDropdownSection(
                        "Mata Pelajaran", 
                        mapelList.map((e) => e['nama_mata_pelajaran'].toString()).toList(), 
                        selectedMapel,
                        (val) {
                          setState(() {
                            selectedMapel = val;
                            selectedMapelId = mapelList.firstWhere((e) => e['nama_mata_pelajaran'] == val)['id'];
                          });
                        }
                      ),
                      const SizedBox(height: 20),
                      _buildDropdownSection(
                        "Jurusan", 
                        jurusanList.map((e) => e['nama_jurusan'].toString()).toList(), 
                        selectedJurusan,
                        (val) {
                          setState(() {
                            selectedJurusan = val;
                            final item = jurusanList.firstWhere((e) => e['nama_jurusan'] == val);
                            selectedJurusanId = item['id'];
                          });
                          if (selectedJurusanId != null) _loadKelas(selectedJurusanId!);
                        }
                      ),
                      const SizedBox(height: 20),
                      _buildDropdownSection(
                        "Kelas", 
                        kelasList.map((e) => e['nama_kelas'].toString()).toList(), 
                        selectedKelas,
                        (val) {
                          setState(() {
                            selectedKelas = val;
                            selectedKelasId = kelasList.firstWhere((e) => e['nama_kelas'] == val)['id'];
                          });
                        }
                      ),
                      const SizedBox(height: 50),
                      Row(
                        children: [
                          _buildButton("Kembali", Colors.grey[400]!, () => Navigator.pop(context)),
                          const Spacer(),
                          _buildButton("Selanjutnya", const Color(0xFF2E5AAC), () {
                            if (selectedMapelId == null || selectedKelasId == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Harap isi semua data"))
                              );
                              return;
                            }
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (c) => PresensiSiswaList(
                                        userName: widget.userName,
                                        mapel: selectedMapel!,
                                        mapelId: selectedMapelId!,
                                        kelasId: selectedKelasId!,
                                        pengajar: widget.userName)));
                          }),
                        ],
                      ),
                    ],
                  ),
                ),
          )
        ],
      ),
      bottomNavigationBar: CustomBottomNav(currentIndex: 0, userName: widget.userName),
    );
  }

  Widget _buildSpecialHeader(String title) {
    return Container(
      height: 180,
      width: double.infinity,
      decoration: const BoxDecoration(
          color: Color(0xFF4C9F38),
          borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(100), bottomRight: Radius.circular(100))),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          Text(title,
              style: const TextStyle(
                  color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text(DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(DateTime.now()),
              style: const TextStyle(color: Colors.white, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildDropdownSection(String label, List<String> items, String? value, Function(String?) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF4C9F38), width: 1),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 4))],
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: value,
              icon: const Icon(Icons.arrow_drop_down, color: Colors.grey, size: 30),
              hint: const Padding(
                padding: EdgeInsets.only(left: 15),
                child: Text(".....", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              items: items.map((String item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                    decoration: BoxDecoration(color: const Color(0xFFD9D9D9), borderRadius: BorderRadius.circular(5)),
                    child: Text(item, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                  ),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildButton(String text, Color color, VoidCallback onTap) {
    return SizedBox(
      width: 120,
      height: 40,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
