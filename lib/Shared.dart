import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  runApp(Local());
}

class Local extends StatelessWidget {
  const Local({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: MyApp());
  }
}

class MyApp extends StatefulWidget {
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final nameController = TextEditingController();
  final ageController = TextEditingController();
  List<Map<String, dynamic>> users = [];
  int nextId = 1;

  @override
  void initState() {
    super.initState();
    loadUsers();
  }

  Future<void> loadUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final String? abc = prefs.getString('users');
    if (abc != null) {
      final List decoded = jsonDecode(abc);
      users = decoded.cast<Map<String, dynamic>>();
      print(users);
    }
    setState(() {});
  }

  Future<void> saveUsers() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('users', jsonEncode(users));
    setState(() {});
  }

  void addUser() {
    final name = nameController.text.trim();
    final age = int.tryParse(ageController.text.trim()) ?? 0;
    if (name.isEmpty || age == 0) return;

    users.add({'id': nextId++, 'name': name, 'age': age});
    saveUsers();
    nameController.clear();
    ageController.clear();
  }

  void updateUser(int index) {
    final name = nameController.text.trim();
    final age = int.tryParse(ageController.text.trim()) ?? 0;
    if (name.isNotEmpty && age != 0) {
      users[index]['name'] = name;
      users[index]['age'] = age;
      saveUsers();
      nameController.clear();
      ageController.clear();
    }
  }

  void deleteUser(int index) {
    users.removeAt(index);
    saveUsers();
  }

  void fillFieldsForEdit(int index) {
    nameController.text = users[index]['name'];
    ageController.text = users[index]['age'].toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('SharedPreferences CRUD')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: ageController,
              decoration: InputDecoration(labelText: 'Age'),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 20),
            FadeInRight(
              child: ElevatedButton(
                onPressed: addUser,
                child: Text('Add User'),
              ),
            ),
            SizedBox(height: 20),
            Divider(),
            Expanded(
              child: ListView.builder(
                itemCount: users.length,
                itemBuilder: (context, index) {
                  final user = users[index];
                  return ListTile(
                    title: Text(
                      'ID: ${user['id']} - ${user['name']} (${user['age']})',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.edit, color: Colors.orange),
                          onPressed: () {
                            fillFieldsForEdit(index);
                            showDialog(
                              context: context,
                              builder:
                                  (_) => AlertDialog(
                                    title: Text('Update User'),
                                    content: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        TextField(
                                          controller: nameController,
                                          decoration: InputDecoration(
                                            labelText: 'Name',
                                          ),
                                        ),
                                        TextField(
                                          controller: ageController,
                                          decoration: InputDecoration(
                                            labelText: 'Age',
                                          ),
                                          keyboardType: TextInputType.number,
                                        ),
                                      ],
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          updateUser(index);
                                          Navigator.pop(context);
                                        },
                                        child: Text('Update'),
                                      ),
                                    ],
                                  ),
                            );
                          },
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () => deleteUser(index),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
