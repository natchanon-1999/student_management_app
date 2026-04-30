import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'add_screen.dart';
import 'edit_screen.dart';
import 'login_screen.dart'; // ✅ เพิ่ม

class ListScreen extends StatefulWidget {
  final Map user; // ✅ เพิ่ม

  const ListScreen({super.key, required this.user}); // ✅ เพิ่ม

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {

  final String baseUrl = "http://localhost:8080/student_management_app";

  String keyword = "";

  Future<List> fetchData() async {
    final res = await http.get(
      Uri.parse("$baseUrl/api/get_students.php"),
    );

    if (res.statusCode == 200) {
      return json.decode(res.body);
    } else {
      throw Exception("โหลดข้อมูลไม่สำเร็จ");
    }
  }

  Future deleteStudent(String id) async {
    await http.post(
      Uri.parse("$baseUrl/api/delete_student.php"),
      body: {"id": id},
    );
    setState(() {});
  }

  void confirmDelete(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("ยืนยัน"),
        content: const Text("ต้องการลบข้อมูลนี้หรือไม่"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("ยกเลิก"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              deleteStudent(id);
            },
            child: const Text("ลบ", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // ✅ แสดงชื่อ + logout
      appBar: AppBar(
        title: Text("Welcome ${widget.user['fullname']}"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
          )
        ],
      ),

      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddScreen()),
          );

          if (result == true) {
            setState(() {});
          }
        },
      ),

      body: Column(
        children: [

          // 🔍 SEARCH
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              decoration: const InputDecoration(
                labelText: "ค้นหา",
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  keyword = value.toLowerCase();
                });
              },
            ),
          ),

          Expanded(
            child: FutureBuilder<List>(
              future: fetchData(),
              builder: (context, snapshot) {

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text("ไม่มีข้อมูล"));
                }

                final data = snapshot.data!;

                final filtered = data.where((u) {
                  final name = (u['name'] ?? "").toString().toLowerCase();
                  return name.contains(keyword);
                }).toList();

                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final u = filtered[i];

                    final imageUrl =
                        "$baseUrl/images/${u['image'] ?? ''}";

                    return Card(
                      margin: const EdgeInsets.all(8),
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            imageUrl,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const Icon(Icons.person),
                          ),
                        ),

                        title: Text(u['name'] ?? "ไม่มีชื่อ"),

                        subtitle: Text(
                          "${u['email'] ?? ''}\n"
                          "${u['phone'] ?? ''}\n"
                          "${u['department'] ?? ''}",
                        ),

                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [

                            // ✏️ EDIT
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.orange),
                              onPressed: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => EditScreen(u),
                                  ),
                                );

                                if (result == true) {
                                  setState(() {});
                                }
                              },
                            ),

                            // ❌ DELETE
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                confirmDelete(u['id'].toString());
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}