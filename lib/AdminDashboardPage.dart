// ... all your imports
import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:file_picker/file_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:http/http.dart' as http;

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  final DatabaseReference usersRef =
  FirebaseDatabase.instance.ref('users');

  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController nameCtrl = TextEditingController();

  String selectedRole = 'doctor';
  bool loading = false;

  List<Map<String, dynamic>> uploadedFiles = [];

  void addUser() async {
    final email = emailCtrl.text.trim();
    final name = nameCtrl.text.trim();

    if ((selectedRole == 'doctor' || selectedRole == 'nurse') &&
        email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Email is required")),
      );
      return;
    }

    if (selectedRole == 'patient' && name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Patient name required")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      Map<String, dynamic> userData = {'role': selectedRole};

      if (selectedRole == 'doctor' || selectedRole == 'nurse') {
        userData['email'] = email;
      } else {
        userData['name'] = name;
        userData['medical_records'] = uploadedFiles;
      }

      await usersRef.push().set(userData);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("$selectedRole added successfully")),
      );

      emailCtrl.clear();
      nameCtrl.clear();
      uploadedFiles.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  // 🔹 Cloudinary Upload (Unsigned)
  Future<void> pickFile() async {
    // --- Permissions ---
    if (Platform.isAndroid) {
      PermissionStatus status;

      if (await Permission.storage.isDenied ||
          await Permission.storage.isRestricted) {
        status = await Permission.manageExternalStorage.request();
      } else {
        status = await Permission.storage.status;
      }

      if (!status.isGranted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Storage permission denied")),
        );
        return;
      }
    }

    // --- Pick file ---
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'png'],
    );

    if (result == null) return;

    final filePath = result.files.first.path;
    final fileName = result.files.first.name;

    if (filePath == null || nameCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Patient name required")),
      );
      return;
    }

    try {
      final uri = Uri.parse(
        "https://api.cloudinary.com/v1_1/dew8cyfu9/auto/upload",
      );


      final request = http.MultipartRequest('POST', uri)
        ..fields['upload_preset'] = 'medical_docs_unsigned'
        ..fields['folder'] = 'patients/${nameCtrl.text}'
        ..files.add(
          await http.MultipartFile.fromPath('file', filePath),
        );

      final response = await request.send();
      final resStr = await response.stream.bytesToString();
      final data = json.decode(resStr);

      if (response.statusCode == 200) {
        setState(() {
          uploadedFiles.add({
            'name': fileName,
            'url': data['secure_url'],
            'uploaded_at': DateTime.now().toIso8601String(),
          });
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("$fileName uploaded")),
        );
      } else {
        throw data['error']['message'];
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Upload failed: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Dashboard"),
        backgroundColor: Colors.teal,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              value: selectedRole,
              items: const [
                DropdownMenuItem(value: 'doctor', child: Text('Doctor')),
                DropdownMenuItem(value: 'nurse', child: Text('Nurse')),
                DropdownMenuItem(value: 'patient', child: Text('Patient')),
              ],
              onChanged: (val) => setState(() => selectedRole = val!),
              decoration: const InputDecoration(
                labelText: "Select Role",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),

            if (selectedRole == 'doctor' || selectedRole == 'nurse')
              TextField(
                controller: emailCtrl,
                decoration: const InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                ),
              ),

            if (selectedRole == 'patient') ...[
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: "Patient Name",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: pickFile,
                child: const Text("Upload Medical Record"),
              ),
              if (uploadedFiles.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: uploadedFiles
                      .map((f) => Text(f['name']))
                      .toList(),
                ),
            ],

            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: loading ? null : addUser,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text("Add $selectedRole"),
            ),
          ],
        ),
      ),
    );
  }
}
