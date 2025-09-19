import 'package:flutter/material.dart';
import 'package:gift_app/services/api_service.dart';
import '../widgets/gift_form.dart';

class GiftScreen extends StatelessWidget {
  const GiftScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isByUser = loginBaseInfor.queryByUserID;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text(
              '🎁 Phát quà',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(width: 16),
            const Text(
              'Chế độ:',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(width: 4),
            Chip(
              label: Text(isByUser ? 'Mã nhân viên' : 'Quẹt thẻ'),
              avatar: Icon(
                isByUser
                    ? Icons.supervised_user_circle_outlined
                    : Icons.credit_card,
                size: 18,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.of(
                context,
              ).pushNamedAndRemoveUntil('/login', (route) => false);
            },
          ),
        ],
      ),

      body: GiftForm(), // ✅ phần nội dung nằm trong gift_form.dart
    );
  }
}
