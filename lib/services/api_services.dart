import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = "http://192.168.13.8:8000/api";

  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/login"),
        headers: {"Accept": "application/json", "Content-Type": "application/json"},
        body: jsonEncode({"email": email, "password": password}),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString("token", data['token']);
        if (data['user'] != null) {
          await prefs.setString("name", data['user']['name']);
          await prefs.setString("role", data['user']['role'] ?? 'guru');
        }
        return {"success": true, "data": data};
      } else {
        return {"success": false, "message": data['message'] ?? "Login gagal"};
      }
    } catch (e) {
      return {"success": false, "message": "Koneksi Gagal: $e"};
    }
  }

  static Future<List<dynamic>> getJurusan() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");
      final response = await http.get(
        Uri.parse("$baseUrl/jurusan"),
        headers: {"Authorization": "Bearer $token", "Accept": "application/json"},
      );
      final data = jsonDecode(response.body);
      return data['data'] ?? [];
    } catch (e) {
      return [];
    }
  }

  static Future<List<dynamic>> getKelas(int jurusanId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");
      final response = await http.get(
        Uri.parse("$baseUrl/kelas/$jurusanId"),
        headers: {"Authorization": "Bearer $token", "Accept": "application/json"},
      );
      final data = jsonDecode(response.body);
      return data['data'] ?? [];
    } catch (e) {
      return [];
    }
  }

  static Future<List<dynamic>> getMapel() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");
      final response = await http.get(
        Uri.parse("$baseUrl/mapel"),
        headers: {"Authorization": "Bearer $token", "Accept": "application/json"},
      );
      final data = jsonDecode(response.body);
      return data['data'] ?? [];
    } catch (e) {
      return [];
    }
  }

  static Future<List<dynamic>> getSiswa(int kelasId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");
      final response = await http.get(
        Uri.parse("$baseUrl/siswa?kelas_id=$kelasId"),
        headers: {"Authorization": "Bearer $token", "Accept": "application/json"},
      );
      final data = jsonDecode(response.body);
      return data['data'] ?? [];
    } catch (e) {
      return [];
    }
  }

  static Future<Map<String, dynamic>> submitAbsensiSiswa({
    required int kelasId,
    required int mapelId,
    required List<Map<String, dynamic>> absensi,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");
      final response = await http.post(
        Uri.parse("$baseUrl/absensi"),
        headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json",
          "Content-Type": "application/json"
        },
        body: jsonEncode({
          "kelas_id": kelasId,
          "mata_pelajaran_id": mapelId,
          "absensi": absensi,
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }

  // API GURU ...
  static Future<Map<String, dynamic>> getPresensiConfig() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");
      final response = await http.get(
        Uri.parse("$baseUrl/presensi-guru/config"),
        headers: {"Authorization": "Bearer $token", "Accept": "application/json"},
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }

  static Future<Map<String, dynamic>> submitPresensiGuru({
    required String status,
    String? latitude,
    String? longitude,
    String? keterangan,
    String? imagePath,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");
      var request = http.MultipartRequest('POST', Uri.parse("$baseUrl/presensi-guru"));
      request.headers.addAll({"Authorization": "Bearer $token", "Accept": "application/json"});
      request.fields['status'] = status;
      if (latitude != null) request.fields['latitude'] = latitude;
      if (longitude != null) request.fields['longitude'] = longitude;
      if (keterangan != null) request.fields['keterangan'] = keterangan;
      if (imagePath != null) request.files.add(await http.MultipartFile.fromPath('foto', imagePath));
      var res = await request.send();
      var response = await http.Response.fromStream(res);
      return jsonDecode(response.body);
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }

  static Future<Map<String, dynamic>> submitPulangGuru({
    required String latitude,
    required String longitude,
    String? imagePath,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");
      var request = http.MultipartRequest('POST', Uri.parse("$baseUrl/presensi-guru/pulang"));
      request.headers.addAll({"Authorization": "Bearer $token", "Accept": "application/json"});
      request.fields['latitude'] = latitude;
      request.fields['longitude'] = longitude;
      if (imagePath != null) request.files.add(await http.MultipartFile.fromPath('foto', imagePath));
      var res = await request.send();
      var response = await http.Response.fromStream(res);
      return jsonDecode(response.body);
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }

  static Future<List<dynamic>> getHistoryGuru() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");
      final response = await http.get(
        Uri.parse("$baseUrl/history-guru"),
        headers: {"Authorization": "Bearer $token", "Accept": "application/json"},
      );
      final data = jsonDecode(response.body);
      return data['data'] ?? [];
    } catch (e) {
      return [];
    }
  }

  static Future<Map<String, dynamic>> downloadReport() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");
      final response = await http.get(
        Uri.parse("$baseUrl/download-report"),
        headers: {"Authorization": "Bearer $token", "Accept": "application/json"},
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }

  static Future<Map<String, dynamic>> getUserProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");
      final response = await http.get(
        Uri.parse("$baseUrl/user"),
        headers: {"Authorization": "Bearer $token", "Accept": "application/json"},
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }

  static Future<Map<String, dynamic>> updatePassword(String oldPass, String newPass) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");
      final response = await http.post(
        Uri.parse("$baseUrl/user/update-password"),
        headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json",
          "Content-Type": "application/json"
        },
        body: jsonEncode({
          "old_password": oldPass,
          "new_password": newPass,
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }

  static Future<Map<String, dynamic>> updateUserStatus(int userId, String status) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");
      final response = await http.post(
        Uri.parse("$baseUrl/user/update-status"),
        headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json",
          "Content-Type": "application/json"
        },
        body: jsonEncode({
          "user_id": userId,
          "status": status,
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }

  static Future<Map<String, dynamic>> submitIzin({
    required String status,
    required String keterangan,
    required String imagePath,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");

      var request = http.MultipartRequest('POST', Uri.parse("$baseUrl/presensi-guru"));
      request.headers.addAll({
        "Authorization": "Bearer $token",
        "Accept": "application/json",
      });

      request.fields['status'] = status;
      request.fields['keterangan'] = keterangan;
      request.files.add(await http.MultipartFile.fromPath('foto', imagePath));

      var res = await request.send();
      var response = await http.Response.fromStream(res);
      return jsonDecode(response.body);
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }

  static Future<Map<String, dynamic>> updateProfilePhoto(String imagePath) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");
      var request = http.MultipartRequest('POST', Uri.parse("$baseUrl/user/update-photo"));
      request.headers.addAll({"Authorization": "Bearer $token", "Accept": "application/json"});
      request.files.add(await http.MultipartFile.fromPath('foto', imagePath));
      var res = await request.send();
      var response = await http.Response.fromStream(res);
      return jsonDecode(response.body);
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }
}
