import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class CreatePasswordPage extends StatefulWidget {
  final String userKey;

  const CreatePasswordPage({
    super.key,
    required this.userKey,
  });

  @override
  State<CreatePasswordPage> createState() => _CreatePasswordPageState();
}

class _CreatePasswordPageState extends State<CreatePasswordPage> {
  final TextEditingController passCtrl = TextEditingController();
  final TextEditingController confirmCtrl = TextEditingController();

  bool loading = false;

  final DatabaseReference usersRef =
  FirebaseDatabase.instance.ref("users");

  Future<void> savePassword() async {
    final pass = passCtrl.text.trim();
    final confirm = confirmCtrl.text.trim();

    if (pass.isEmpty || confirm.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Fill all fields")),
      );
      return;
    }

    if (pass != confirm) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Passwords do not match")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      await usersRef.child(widget.userKey).update({
        "password": pass,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Password created successfully")),
      );

      Navigator.popUntil(context, (route) => route.isFirst);
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create Password")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: passCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: "New Password"),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: confirmCtrl,
              obscureText: true,
              decoration:
              const InputDecoration(labelText: "Confirm Password"),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: loading ? null : savePassword,
              child: loading
                  ? const CircularProgressIndicator()
                  : const Text("Save Password"),
            ),
          ],
        ),
      ),
    );
  }
}
