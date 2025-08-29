import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/login_form.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appVersion = loginBaseInfor.version ?? '--';

    return Scaffold(
      appBar: AppBar(title: Text('🎁 Đăng nhập')),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: LoginForm(),
          ),
          Positioned(
            bottom: 12,
            right: 12, // ✅ căn phải
            child: Text(
              'Phiên bản: $appVersion',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}
