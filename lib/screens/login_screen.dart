import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'list_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  final usernameCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();

  final String baseUrl = "http://localhost:8080/student_management_app";

  bool isLoading = false;

  Future login() async {

    // 🔴 เช็คค่าว่าง
    if (usernameCtrl.text.isEmpty || passwordCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("กรอกข้อมูลให้ครบ")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      var res = await http.post(
        Uri.parse("$baseUrl/api/login.php"),
        body: {
          "username": usernameCtrl.text,
          "password": passwordCtrl.text,
        },
      );

      var data = json.decode(res.body);

      setState(() => isLoading = false);

      if (data['id'] != null) {
        // ✅ login สำเร็จ
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ListScreen(user: data),
          ),
        );
      } else {
        // ❌ login fail
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Username หรือ Password ไม่ถูกต้อง")),
        );
      }

    } catch (e) {
      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("เชื่อมต่อเซิร์ฟเวอร์ไม่ได้")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Login")),

      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              const Icon(Icons.person, size: 80),
              const SizedBox(height: 20),

              TextField(
                controller: usernameCtrl,
                decoration: const InputDecoration(
                  labelText: "Username",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 15),

              TextField(
                controller: passwordCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: "Password",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : login,
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Login"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}