import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import '../../services/api_services.dart';
import '../../widgets/common_header.dart';
import '../../widgets/custom_bottom_nav.dart';
import '../home/history_page.dart';

class AbsenGuruForm extends StatefulWidget {
  final String userName;
  final String type; // Masuk atau Pulang
  const AbsenGuruForm({super.key, required this.userName, required this.type});

  @override
  State<AbsenGuruForm> createState() => _AbsenGuruFormState();
}

class _AbsenGuruFormState extends State<AbsenGuruForm> {
  File? _image;
  final _picker = ImagePicker();
  String _locationText = "Mendapatkan Lokasi...";
  Position? _currentPosition;
  bool _isLoading = false;
  
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();
  final TextEditingController _keteranganController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _determinePosition();
    _dateController.text = DateFormat('dd/MM/yyyy').format(DateTime.now());
    _timeController.text = DateFormat('HH:mm').format(DateTime.now());
  }

  Future<void> _determinePosition() async {
    try {
      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      setState(() {
        _currentPosition = position;
        _locationText = "${position.latitude}, ${position.longitude}";
      });
    } catch (e) {
      setState(() => _locationText = "Gagal mengambil lokasi");
    }
  }

  Future<void> _submitAbsensi() async {
    if (_image == null && widget.type == "Masuk") {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Foto wajib diambil!")));
      return;
    }

    setState(() => _isLoading = true);

    Map<String, dynamic> result;
    if (widget.type == "Masuk") {
      result = await ApiService.submitPresensiGuru(
        status: 'hadir',
        latitude: _currentPosition?.latitude.toString(),
        longitude: _currentPosition?.longitude.toString(),
        keterangan: _keteranganController.text,
        imagePath: _image?.path,
      );
    } else {
      result = await ApiService.submitPulangGuru(
        latitude: _currentPosition?.latitude.toString() ?? "",
        longitude: _currentPosition?.longitude.toString() ?? "",
        imagePath: _image?.path,
      );
    }

    setState(() => _isLoading = false);

    if (result['success']) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message'])));
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => HistoryPage(userName: widget.userName)));
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(result['message']),
        backgroundColor: Colors.red,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          CommonHeader(userName: widget.userName),
          Expanded(
            child: _isLoading 
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Ambil Foto Selfie", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: () async {
                          final p = await _picker.pickImage(source: ImageSource.camera, imageQuality: 50);
                          if (p != null) setState(() => _image = File(p.path));
                        },
                        child: Container(
                          height: 180,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.grey[300], 
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: _image == null 
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center, 
                                children: [
                                  Icon(Icons.camera_alt_outlined, size: 80, color: Colors.grey[600]), 
                                  const Text("Klik Untuk Ambil Foto", style: TextStyle(fontSize: 12, color: Colors.black54))
                                ]
                              )
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(15), 
                                child: Image.file(_image!, fit: BoxFit.cover)
                              ),
                        ),
                      ),
                      const SizedBox(height: 25),
                      _buildLabelInput("Status Presensi", "Hadir (${widget.type})", enabled: false),
                      _buildLabelInput("Lokasi Sekarang (GPS)", _locationText, enabled: false),
                      _buildLabelInput("Keterangan / Alasan", "Masukkan keterangan (opsional)", controller: _keteranganController),
                      
                      const SizedBox(height: 30),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => Navigator.pop(context), 
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[400]), 
                              child: const Text("Batal", style: TextStyle(color: Colors.white))
                            )
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _submitAbsensi, 
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[700]), 
                              child: const Text("Kirim Absen", style: TextStyle(color: Colors.white))
                            )
                          ),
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

  Widget _buildLabelInput(String label, String hint, {bool enabled = true, TextEditingController? controller}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          TextField(
            controller: controller ?? (enabled ? null : TextEditingController(text: hint)),
            enabled: enabled,
            decoration: InputDecoration(
              hintText: hint,
              filled: true,
              fillColor: enabled ? Colors.grey[100] : Colors.grey[300],
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }
}
