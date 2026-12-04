import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

import 'otp_page.dart';
import 'AdminDashboardPage.dart';
import 'otp_sender.dart';
import 'login_password_page.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController passCtrl = TextEditingController();

  final DatabaseReference usersRef =
  FirebaseDatabase.instance.ref("users");

  bool isITUser = false;
  bool loading = false;
  String buttonText = "Continue";

  int generateOTP() {
    return 100000 + (DateTime.now().millisecondsSinceEpoch % 900000);
  }

  Future<void> handleContinue() async {
    final email = emailCtrl.text.trim();
    final adminPassword = passCtrl.text.trim();

    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter email")),
      );
      return;
    }

    // ================= ADMIN FLOW =================
    if (isITUser) {
      if (adminPassword.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Enter admin password")),
        );
        return;
      }

      if (email == "kazyj178@gmail.com" &&
          adminPassword == "9844732406") {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => AdminDashboardPage()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Invalid admin credentials")),
        );
      }
      return;
    }

    // ================= NON-IT FLOW =================
    setState(() => loading = true);

    try {
      final snapshot = await usersRef
          .orderByChild("email")
          .equalTo(email)
          .get();

      if (!snapshot.exists) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Access denied. Contact admin.")),
        );
        return;
      }

      final Map data = snapshot.value as Map;
      final String userKey = data.keys.first;
      final Map userData = data[userKey];

      final bool hasPassword =
          userData.containsKey("password") &&
              userData["password"] != null &&
              userData["password"].toString().isNotEmpty;

      // 🔐 EXISTING USER → LOGIN
      if (hasPassword) {
        setState(() => buttonText = "Login");

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => LoginPasswordPage(
              email: email,
              userKey: userKey,
            ),
          ),
        );
        return;
      }

      // ❌ FIRST TIME USER → OTP
      setState(() => buttonText = "Send OTP");

      final otp = generateOTP();
      await sendEmailOTP(email, otp);

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OTPPage(
            email: email,
            otp: otp,
            userKey: userKey,
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Something went wrong")),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF081A24),
              Color(0xFF0F2D44),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 60),

                // LOGO
                Container(
                  height: 64,
                  width: 64,
                  decoration: BoxDecoration(
                    color: Colors.tealAccent,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.health_and_safety,
                    color: Color(0xFF081A24),
                    size: 36,
                  ),
                ),

                const SizedBox(height: 32),

                const Text(
                  "Welcome to Healthly",
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  "Secure access for doctors & caretakers",
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.65),
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 40),

                // ROLE TOGGLE
                Row(
                  children: [
                    _roleChip("IT / Admin", isITUser, () {
                      setState(() {
                        isITUser = true;
                        buttonText = "Continue";
                      });
                    }),
                    const SizedBox(width: 14),
                    _roleChip("Non-IT", !isITUser, () {
                      setState(() {
                        isITUser = false;
                        buttonText = "Continue";
                      });
                    }),
                  ],
                ),

                const SizedBox(height: 32),

                // EMAIL FIELD
                _inputField(
                  controller: emailCtrl,
                  hint: "Email",
                  icon: Icons.email,
                  obscure: false,
                  onChanged: (_) {
                    if (buttonText != "Continue") {
                      setState(() => buttonText = "Continue");
                    }
                  },
                ),

                if (isITUser) ...[
                  const SizedBox(height: 20),
                  _inputField(
                    controller: passCtrl,
                    hint: "Admin Password",
                    icon: Icons.lock,
                    obscure: true,
                  ),
                ],

                const SizedBox(height: 40),

                // BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: loading ? null : handleContinue,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.tealAccent,
                      foregroundColor: const Color(0xFF081A24),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: loading
                        ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF081A24),
                      ),
                    )
                        : Text(
                      buttonText,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 60),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ================= UI HELPERS =================

  Widget _inputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required bool obscure,
    Function(String)? onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(18),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        onChanged: onChanged,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
          prefixIcon: Icon(icon, color: Colors.tealAccent),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 18,
            horizontal: 16,
          ),
        ),
      ),
    );
  }

  Widget _roleChip(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color:
          active ? Colors.tealAccent : Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? const Color(0xFF081A24) : Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
