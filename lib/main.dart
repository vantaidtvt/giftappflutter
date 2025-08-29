import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'screens/gift_screen.dart'; // ✅ sửa lại từ views → screens

void main() {
  runApp(const GiftApp());
}

class GiftApp extends StatelessWidget {
  const GiftApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GiftApp',
      theme: ThemeData(primarySwatch: Colors.teal),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/gift': (context) => const GiftScreen(),
      },
    );
  }
}
