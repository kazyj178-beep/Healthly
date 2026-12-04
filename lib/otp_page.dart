import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'create_password_page.dart';


class OTPPage extends StatefulWidget {
  final String email;
  final int otp;
  final String userKey;

  const OTPPage({
    super.key,
    required this.email,
    required this.otp,
    required this.userKey,
  });

  @override
  State<OTPPage> createState() => _OTPPageState();
}

class _OTPPageState extends State<OTPPage> {
  final TextEditingController otpCtrl = TextEditingController();

  final DatabaseReference usersRef =
  FirebaseDatabase.instance.ref("users");

  void verifyOTP() async {
    if (otpCtrl.text.trim() != widget.otp.toString()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid OTP")),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => CreatePasswordPage(userKey: widget.userKey),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Verify OTP")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text("OTP sent to ${widget.email}"),
            TextField(
              controller: otpCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Enter OTP"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: verifyOTP,
              child: const Text("Verify"),
            ),
          ],
        ),
      ),
    );
  }
}
