import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'chat_screen.dart';

class DiscoverUsersScreen extends StatefulWidget {
  const DiscoverUsersScreen({super.key});

  @override
  State<DiscoverUsersScreen> createState() => _DiscoverUsersScreenState();
}

class _DiscoverUsersScreenState extends State<DiscoverUsersScreen> {

  List<Map<String, dynamic>> users = [];
  List<Map<String, dynamic>> filteredUsers = [];

  TextEditingController searchController = TextEditingController();

  String myEmail = "";
  bool isLoading = true;

  String? selectedCourse = "All";
  String? selectedYear = "All";

  final List<String> courses = ["All", "CSE", "IT", "ECE", "ME"];
  final List<String> years = ["All", "1", "2", "3", "4", "5", "6", "7", "8"];

  final String baseUrl = "http://10.0.2.2:8082";

  @override
  void initState() {
    super.initState();
    loadUsers();
  }

  Future<void> loadUsers() async {
    final prefs = await SharedPreferences.getInstance();
    myEmail = prefs.getString("email") ?? "";

    try {
      final response = await http.get(
        Uri.parse("$baseUrl/api/users"),
        headers: {
          "Authorization": "Bearer ${prefs.getString("token")}"
        },
      );

      if (response.statusCode == 200) {
        List data = jsonDecode(response.body);

        users = data.map((e) => {
              "name": e["fullName"] ?? "",
              "email": e["email"] ?? "",
              "course": e["branch"] ?? "N/A",
              "year": (e["semester"] ?? "").toString(),
              "image": e["profileImage"] ?? ""
            }).toList();

        users.removeWhere((u) => u["email"] == myEmail);

        setState(() {
          filteredUsers = users;
          isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetching users: $e");
      setState(() => isLoading = false);
    }
  }

  void applyFilters() {
    String query = searchController.text.toLowerCase();

    setState(() {
      filteredUsers = users.where((user) {
        final matchName =
            user["name"].toLowerCase().contains(query);

        final matchCourse = selectedCourse == "All" ||
            user["course"] == selectedCourse;

        final matchYear = selectedYear == "All" ||
            user["year"] == selectedYear;

        return matchName && matchCourse && matchYear;
      }).toList();
    });
  }

  /// 🔥 FIX: SAVE CHAT BEFORE OPENING
  Future<void> openChat(Map<String, dynamic> user) async {

    final prefs = await SharedPreferences.getInstance();

    List<String> stored = prefs.getStringList("recent_chats") ?? [];

    Map<String, dynamic> newChat = {
      "name": user["name"],
      "email": user["email"],
      "studentId": user["email"], // using email as id
      "lastMessage": "",
      "time": DateTime.now().toString(),
      "imagePath": "" // optional for now
    };

    // remove duplicate
    stored.removeWhere((e) {
      final decoded = jsonDecode(e);
      return decoded["email"] == user["email"];
    });

    stored.add(jsonEncode(newChat));

    await prefs.setStringList("recent_chats", stored);

    print("✅ Chat saved for: ${user["email"]}");

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          receiverEmail: user["email"],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("Find Students"),
      ),

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.blueAccent),
            )
          : Column(
              children: [

                Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextField(
                    controller: searchController,
                    onChanged: (_) => applyFilters(),
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Search by name...",
                      hintStyle: const TextStyle(color: Colors.white54),
                      filled: true,
                      fillColor: Colors.white10,
                      prefixIcon:
                          const Icon(Icons.search, color: Colors.white),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [

                      DropdownButton<String>(
                        value: selectedCourse,
                        dropdownColor: Colors.black,
                        style: const TextStyle(color: Colors.white),
                        underline: const SizedBox(),
                        items: courses.map((c) {
                          return DropdownMenuItem(
                            value: c,
                            child: Text(c),
                          );
                        }).toList(),
                        onChanged: (val) {
                          selectedCourse = val;
                          applyFilters();
                        },
                      ),

                      DropdownButton<String>(
                        value: selectedYear,
                        dropdownColor: Colors.black,
                        style: const TextStyle(color: Colors.white),
                        underline: const SizedBox(),
                        items: years.map((y) {
                          return DropdownMenuItem(
                            value: y,
                            child: Text("Sem $y"),
                          );
                        }).toList(),
                        onChanged: (val) {
                          selectedYear = val;
                          applyFilters();
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                Expanded(
                  child: filteredUsers.isEmpty
                      ? const Center(
                          child: Text(
                            "No users found",
                            style: TextStyle(color: Colors.white54),
                          ),
                        )
                      : ListView.builder(
                          itemCount: filteredUsers.length,
                          itemBuilder: (context, index) {

                            final user = filteredUsers[index];

                            return ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: Colors.blueAccent,
                                child: Icon(Icons.person, color: Colors.white),
                              ),

                              title: Text(
                                user["name"],
                                style: const TextStyle(color: Colors.white),
                              ),

                              subtitle: Text(
                                "${user["course"]} • Sem ${user["year"]}",
                                style: const TextStyle(color: Colors.white54),
                              ),

                              onTap: () => openChat(user), // 🔥 FIX HERE
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}