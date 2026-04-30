import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'pages/auth/login_page.dart';
import 'pages/main_navigation.dart';
import 'pages/admin/admin_dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  
  final prefs = await SharedPreferences.getInstance();
  final String? token = prefs.getString('token');
  final String? userName = prefs.getString('name');
  final String? role = prefs.getString('role');

  // Tentukan halaman awal berdasarkan token
  Widget initialPage;
  if (token != null && token.isNotEmpty) {
    if (role == 'admin') {
      initialPage = AdminDashboard(userName: userName ?? "Admin");
    } else {
      initialPage = MainNavigation(userName: userName ?? "User");
    }
  } else {
    initialPage = const LoginPage();
  }

  runApp(MyApp(homePage: initialPage));
}

class MyApp extends StatelessWidget {
  final Widget homePage;

  const MyApp({super.key, required this.homePage});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Absensi SMK Darun Najah',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: Colors.white,
        useMaterial3: true,
      ),
      home: homePage,
      routes: {
        '/login': (context) => const LoginPage(),
        '/admin': (context) => AdminDashboard(userName: "Admin"),
      },
    );
  }
}
