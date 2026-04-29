import 'dart:ui';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  final nameController = TextEditingController();
  final idController = TextEditingController();

  String? selectedCourse;
  String? selectedYear;

  File? imageFile;
  String? profileImage;

  final picker = ImagePicker();

  final List<String> courses = ["CSE", "IT", "ECE", "ME"];
  final List<String> years = ["1st", "2nd", "3rd", "4th"];

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  /// 🔥 LOAD PROFILE
  Future<void> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();

    String? storedProfile = prefs.getString("profile");

    if (storedProfile != null) {
      final data = jsonDecode(storedProfile);

      setState(() {
        nameController.text = data["name"] ?? "";
        idController.text = data["id"] ?? "";
        selectedCourse = data["course"];
        selectedYear = data["year"];

        /// ✅ FIXED KEY
        profileImage = data["imagePath"];

        if (profileImage != null) {
          imageFile = File(profileImage!);
        }
      });
    } else {
      nameController.text = prefs.getString("name") ?? "";
      idController.text = prefs.getString("studentId") ?? "";
    }
  }

  /// 📸 PICK IMAGE
  Future<void> pickImage() async {
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        imageFile = File(picked.path);
        profileImage = picked.path;
      });
    }
  }

  /// 💾 SAVE PROFILE (FIXED 🔥)
  Future<void> saveProfile() async {
    if (nameController.text.isEmpty ||
        idController.text.isEmpty ||
        selectedCourse == null ||
        selectedYear == null ||
        profileImage == null) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Fill all fields")),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();

    Map<String, dynamic> profile = {
      "name": nameController.text,
      "id": idController.text,
      "studentId": idController.text,
      "course": selectedCourse,
      "year": selectedYear,

      /// ✅ FIXED KEY
      "imagePath": profileImage,
    };

    /// ✅ SAVE CURRENT USER
    await prefs.setString("profile", jsonEncode(profile));

    /// 🔥 UPDATE GLOBAL USERS LIST
    List<String> users = prefs.getStringList("all_users") ?? [];

    users.removeWhere((u) =>
        jsonDecode(u)["studentId"] == profile["studentId"]);

    users.add(jsonEncode(profile));

    await prefs.setStringList("all_users", users);

    Navigator.pushReplacementNamed(context, "/home");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF0F2027),
              Color(0xFF1A1A2E),
              Color(0xFF16213E),
            ],
          ),
        ),

        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [

                const SizedBox(height: 20),

                /// 👤 PROFILE IMAGE
                GestureDetector(
                  onTap: pickImage,
                  child: CircleAvatar(
                    radius: 55,
                    backgroundColor: Colors.white10,
                    backgroundImage:
                        imageFile != null ? FileImage(imageFile!) : null,
                    child: imageFile == null
                        ? const Icon(Icons.add_a_photo, color: Colors.white54)
                        : null,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  "Tap to add profile picture",
                  style: TextStyle(color: Colors.white54),
                ),

                const SizedBox(height: 30),

                buildField("Name", nameController),
                buildField("Student ID", idController),

                buildDropdown("Course", courses, selectedCourse, (val) {
                  setState(() => selectedCourse = val);
                }),

                buildDropdown("Year", years, selectedYear, (val) {
                  setState(() => selectedYear = val);
                }),

                const SizedBox(height: 30),

                /// 💾 SAVE BUTTON
                GestureDetector(
                  onTap: saveProfile,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    height: 55,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      gradient: const LinearGradient(
                        colors: [Colors.blueAccent, Colors.purpleAccent],
                      ),
                    ),
                    child: const Center(
                      child: Text(
                        "Save Profile",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                /// 🚪 LOGOUT BUTTON
                GestureDetector(
                  onTap: () async {
                    final prefs = await SharedPreferences.getInstance();

                    await prefs.remove("token");
                    await prefs.remove("name");
                    await prefs.remove("studentId");

                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      "/login",
                      (route) => false,
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    height: 50,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(color: Colors.redAccent),
                    ),
                    child: const Center(
                      child: Text(
                        "Logout",
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildField(String hint, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white54),
          filled: true,
          fillColor: Colors.white10,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
    );
  }

  Widget buildDropdown(String title, List<String> items, String? value, Function(String?) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: DropdownButtonFormField<String>(
        dropdownColor: Colors.black,
        value: value,
        hint: Text(title, style: const TextStyle(color: Colors.white54)),
        items: items.map((item) {
          return DropdownMenuItem(
            value: item,
            child: Text(item),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }
}