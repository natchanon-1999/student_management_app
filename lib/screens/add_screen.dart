import 'dart:typed_data'; // ✅ ใช้แทน dart:io
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class AddScreen extends StatefulWidget {
  const AddScreen({super.key});

  @override
  State<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends State<AddScreen> {

  final String baseUrl = "http://localhost:8080/student_management_app";

  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final deptCtrl = TextEditingController();

  Uint8List? imageBytes;   // ✅ ใช้แทน File
  XFile? pickedFile;

  bool isLoading = false;

  // 📸 เลือกรูป (รองรับ web)
  Future pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);

    if (picked != null) {
      final bytes = await picked.readAsBytes();

      setState(() {
        pickedFile = picked;
        imageBytes = bytes;
      });
    }
  }

  // 💾 บันทึกข้อมูล
  Future saveData() async {

    if (nameCtrl.text.isEmpty ||
        emailCtrl.text.isEmpty ||
        phoneCtrl.text.isEmpty ||
        deptCtrl.text.isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("กรอกข้อมูลให้ครบ")),
      );
      return;
    }

    setState(() => isLoading = true);

    var request = http.MultipartRequest(
      "POST",
      Uri.parse("$baseUrl/api/insert_student.php"),
    );

    request.fields['name'] = nameCtrl.text;
    request.fields['email'] = emailCtrl.text;
    request.fields['phone'] = phoneCtrl.text;
    request.fields['department'] = deptCtrl.text;

    // ✅ upload รูปแบบ web
    if (pickedFile != null && imageBytes != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          imageBytes!,
          filename: pickedFile!.name,
        ),
      );
    }

    var res = await request.send();

    setState(() => isLoading = false);

    if (res.statusCode == 200 && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("เพิ่มข้อมูลสำเร็จ")),
      );

      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("เพิ่มไม่สำเร็จ")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("เพิ่มนักศึกษา")),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            // 📷 รูป
            GestureDetector(
              onTap: pickImage,
              child: imageBytes == null
                  ? Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.camera_alt),
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.memory(
                        imageBytes!,
                        width: 120,
                        height: 120,
                        fit: BoxFit.cover,
                      ),
                    ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: "ชื่อ"),
            ),
            TextField(
              controller: emailCtrl,
              decoration: const InputDecoration(labelText: "Email"),
            ),
            TextField(
              controller: phoneCtrl,
              decoration: const InputDecoration(labelText: "Phone"),
            ),
            TextField(
              controller: deptCtrl,
              decoration: const InputDecoration(labelText: "Department"),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: isLoading ? null : saveData,
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("บันทึก"),
            ),
          ],
        ),
      ),
    );
  }
}