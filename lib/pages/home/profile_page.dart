import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/api_services.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_bottom_nav.dart';
import '../auth/login_page.dart';
import '../auth/forgot_password_page.dart';

class ProfilePage extends StatefulWidget {
  final String userName;
  const ProfilePage({super.key, required this.userName});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Map<String, dynamic>? _userData;
  bool _isLoading = true;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    try {
      final response = await ApiService.getUserProfile();
      
      // Cek apakah data berhasil diambil (biasanya sukses jika status code 200)
      if (response['success'] == true) {
        setState(() {
          _userData = response['data'];
          _isLoading = false;
        });
      } else {
        // Jika gagal (misal token habis), matikan loading agar tidak muter terus
        setState(() => _isLoading = false);
        debugPrint("Gagal ambil profile: ${response['message']}");
      }
    } catch (e) {
      // Jika ada error koneksi/crash, pastikan loading tetap mati
      setState(() => _isLoading = false);
      debugPrint("Error Fetch Profile: $e");
    }
  }

  Future<void> _toggleStatus() async {
    String currentStatus = _userData?['status'] ?? 'aktif';
    String newStatus = currentStatus == 'aktif' ? 'nonaktif' : 'aktif';

    // Konfirmasi dulu
    bool? confirm = await showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text("Ubah Status"),
        content: Text("Ubah status user menjadi ${newStatus.toUpperCase()}?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text("Batal")),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text("Ya, Ubah")),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);
    final result = await ApiService.updateUserStatus(_userData?['id'], newStatus);
    
    if (!mounted) return;

    if (result['success']) {
      _fetchProfile(); // Refresh data
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message']), backgroundColor: Colors.green),
      );
    } else {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? "Gagal ubah status"), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _pickAndUploadImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 50);
    if (image == null) return;

    setState(() => _isLoading = true);
    final result = await ApiService.updateProfilePhoto(image.path);
    
    if (!mounted) return;

    if (result['success']) {
      _fetchProfile(); // Refresh data untuk mendapatkan URL foto baru
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Foto profil berhasil diperbarui"), backgroundColor: Colors.green),
      );
    } else {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? "Gagal upload foto"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : Column(
            children: [
              _buildProfileHeader(),
              const SizedBox(height: 70), 
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 25),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      Text(
                        (_userData?['name'] ?? widget.userName).toUpperCase(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: _userData?['role'] == 'admin' ? _toggleStatus : null,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 4),
                          decoration: BoxDecoration(
                            color: (_userData?['status'] ?? 'aktif') == 'aktif' ? Colors.green[600] : Colors.red[600],
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            (_userData?['status'] ?? 'AKTIF').toUpperCase(),
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      _buildProfileCard(
                        Icons.badge_outlined, 
                        "Jabatan", 
                        _userData?['role'] == 'admin' ? "Administrator" : "Tenaga Pengajar"
                      ),
                      _buildProfileCard(Icons.email_outlined, "Email", _userData?['email'] ?? "-"),
                      _buildProfileCard(Icons.phone_android_outlined, "No. WhatsApp", _userData?['guru']?['no_hp'] ?? "-"),
                      const SizedBox(height: 20),
                      TextButton(
                        onPressed: () => Navigator.push(
                            context, MaterialPageRoute(builder: (c) => ForgotPasswordPage(userName: widget.userName))),
                        child: const Text(
                          "Ganti Password?",
                          style: TextStyle(color: Colors.blue, fontWeight: FontWeight.w500),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () async {
                            // 1. Hapus data dari SharedPreferences
                            SharedPreferences prefs = await SharedPreferences.getInstance();
                            await prefs.clear(); // Menghapus token, name, role, dll.

                            // 2. Kembali ke halaman login dan hapus semua tumpukan halaman
                            if (!mounted) return;
                            Navigator.pushAndRemoveUntil(
                                context, 
                                MaterialPageRoute(builder: (c) => const LoginPage()), 
                                (r) => false
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red[800],
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text(
                            "LOG OUT",
                            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              )
            ],
          ),
    );
  }

  Widget _buildProfileHeader() {
    String? photoName = _userData?['foto'];
    // Gunakan endpoint API yang sudah kita buat sebelumnya untuk mengambil gambar
    String photoUrl = "http://192.168.0.2:8000/api/get-foto/$photoName";

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        Container(
          height: 180,
          width: double.infinity,
          decoration: const BoxDecoration(
            color: kPrimaryColor,
            borderRadius: BorderRadius.only(bottomLeft: Radius.circular(150), bottomRight: Radius.circular(150)),
          ),
          child: const Padding(
            padding: EdgeInsets.only(top: 50),
            child: Text(
              "Profile Guru",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        Positioned(
          bottom: -60,
          child: Stack(
            children: [
              Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 4),
                  image: photoName != null
                      ? DecorationImage(image: NetworkImage(photoUrl), fit: BoxFit.cover)
                      : null,
                ),
                child: photoName == null
                    ? const Icon(Icons.person, size: 80, color: Colors.grey)
                    : null,
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: _pickAndUploadImage,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
                    child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProfileCard(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 30, color: Colors.black87),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}
