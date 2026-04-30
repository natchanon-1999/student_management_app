import 'dart:typed_data'; // ✅ แทน dart:io
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class EditScreen extends StatefulWidget {
  final Map data;

  const EditScreen(this.data, {super.key});

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {

  final String baseUrl = "http://localhost:8080/student_management_app";

  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final deptCtrl = TextEditingController();

  Uint8List? imageBytes;   // ✅ ใช้แทน File
  XFile? pickedFile;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    nameCtrl.text = widget.data['name'] ?? "";
    emailCtrl.text = widget.data['email'] ?? "";
    phoneCtrl.text = widget.data['phone'] ?? "";
    deptCtrl.text = widget.data['department'] ?? "";
  }

  // 📸 เลือกรูป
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

  // 🔄 อัปเดตข้อมูล
  Future updateData() async {

    setState(() => isLoading = true);

    var request = http.MultipartRequest(
      'POST',
      Uri.parse("$baseUrl/api/update_student.php"),
    );

    request.fields['id'] = widget.data['id'].toString();
    request.fields['name'] = nameCtrl.text;
    request.fields['email'] = emailCtrl.text;
    request.fields['phone'] = phoneCtrl.text;
    request.fields['department'] = deptCtrl.text;

    // ✅ upload แบบ web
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
        const SnackBar(content: Text("แก้ไขสำเร็จ")),
      );

      Navigator.pop(context, true); // 🔥 refresh list
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("แก้ไขไม่สำเร็จ")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("แก้ไขข้อมูล")),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            // 📷 รูป
            GestureDetector(
              onTap: pickImage,
              child: imageBytes != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.memory(
                        imageBytes!,
                        height: 120,
                        width: 120,
                        fit: BoxFit.cover,
                      ),
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        "$baseUrl/images/${widget.data['image'] ?? ''}",
                        height: 120,
                        width: 120,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.person, size: 60),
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
              onPressed: isLoading ? null : updateData,
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("อัปเดต"),
            ),
          ],
        ),
      ),
    );
  }
}