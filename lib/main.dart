import 'package:flutter/material.dart';
import 'package:student_management_app/screens/list_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp( // ❗ เอา const ออก
      debugShowCheckedModeBanner: false,
      home: const ListScreen(), // ✅ ใส่ const ตรงนี้แทน
    );
  }
}