import '../widgets/particle_background.dart';
import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:ui';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {

  late AnimationController controller;

  final TextEditingController studentIdController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool isLoading = false;
  bool showPassword = false;

  final String baseUrl = "http://10.0.2.2:8082";

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 22),
    )..repeat();
  }

  @override
  void dispose() {
    controller.dispose();
    studentIdController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> login() async {

    String studentId = studentIdController.text.trim();
    String password = passwordController.text.trim();

    if (studentId.isEmpty || password.isEmpty) {
      showMessage("Please enter Student ID and Password");
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {

      final response = await http.post(
        Uri.parse("$baseUrl/api/auth/login"),
        headers: {
          "Content-Type": "application/json"
        },
        body: jsonEncode({
          "studentId": studentId,
          "password": password
        }),
      );

      setState(() {
        isLoading = false;
      });

      if (response.statusCode == 200) {

        final data = jsonDecode(response.body);

        String token = data["token"];

        // 🔥 FIX: CREATE EMAIL PROPERLY
        String email = "$studentId@geu.ac.in";

        final prefs = await SharedPreferences.getInstance();

        await prefs.setString("token", token);

        /// 🔥 MOST IMPORTANT FIX (FOR CHAT)
        await prefs.setString("email", email);

        // optional
        await prefs.setString("studentId", studentId);
        await prefs.setString("name", studentId);

        print("✅ Saved Email: $email");

        showMessage("Login successful");

        Navigator.pushReplacementNamed(context, "/home");

      } else {

        String message = response.body.toLowerCase();

        if (message.contains("not verified")) {
          showMessage("Please verify your account first");
        } else if (message.contains("not found")) {
          showMessage("User not found. Please sign up first");
        } else if (message.contains("password")) {
          showMessage("Incorrect password");
        } else {
          showMessage(response.body);
        }
      }

    } catch (e) {

      setState(() {
        isLoading = false;
      });

      showMessage("Server connection failed");
    }
  }

  void showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.black87,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: AnimatedBuilder(
        animation: controller,
        builder: (context, child) {

          double value = sin(controller.value * 2 * pi);

          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(-1 + value, -1),
                end: Alignment(1, 1),
                colors: const [
                  Color(0xFF020617),
                  Color(0xFF020617),
                  Color(0xFF0B1F3A),
                  Color(0xFF020617),
                ],
              ),
            ),

            child: Stack(
              children: [

                const ParticleBackground(),

                Positioned(
                  top: -140,
                  left: -100,
                  child: glowBlob(280),
                ),

                Positioned(
                  bottom: -160,
                  right: -120,
                  child: glowBlob(320),
                ),

                Center(
                  child: AnimatedContainer(
                    duration: const Duration(seconds: 4),
                    width: 360,
                    height: 420,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF1D4ED8).withOpacity(0.25),
                          blurRadius: 120,
                          spreadRadius: -20,
                        )
                      ],
                    ),
                  ),
                ),

                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(26),

                    child: BackdropFilter(
                      filter: ImageFilter.blur(
                        sigmaX: 30,
                        sigmaY: 30,
                      ),

                      child: Container(
                        width: 330,
                        padding: const EdgeInsets.all(30),

                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.1),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF1D4ED8).withOpacity(0.35),
                              blurRadius: 80,
                              spreadRadius: -10,
                            )
                          ],
                        ),

                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [

                            const Text(
                              "Welcome Back",
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.3,
                                color: Colors.white,
                              ),
                            ),

                            const SizedBox(height: 30),

                            studentIdField(),

                            const SizedBox(height: 18),

                            passwordField(),

                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () {
                                  Navigator.pushNamed(context, "/forgot-password");
                                },
                                child: const Text(
                                  "Forgot Password?",
                                  style: TextStyle(color: Color(0xFF06B6D4)),
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            glowingButton(),

                            const SizedBox(height: 16),

                            TextButton(
                              onPressed: () {
                                Navigator.pushNamed(context, "/register");
                              },
                              child: const Text(
                                "Don't have an account? Sign Up",
                                style: TextStyle(
                                  color: Color(0xFF06B6D4),
                                ),
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              ],
            ),
          );
        },
      ),
    );
  }

  Widget studentIdField() {
    return TextField(
      controller: studentIdController,
      keyboardType: TextInputType.number,
      style: const TextStyle(color: Colors.white),

      decoration: InputDecoration(
        hintText: "Student ID",
        suffixText: "@geu.ac.in",
        suffixStyle: const TextStyle(color: Colors.white54),

        hintStyle: TextStyle(
          color: Colors.white.withOpacity(0.6),
        ),

        filled: true,
        fillColor: Colors.black.withOpacity(0.35),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Colors.white.withOpacity(0.15),
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Color(0xFF1D4ED8),
            width: 2,
          ),
        ),
      ),
    );
  }

  Widget passwordField() {
    return TextField(
      controller: passwordController,
      obscureText: !showPassword,
      style: const TextStyle(color: Colors.white),

      decoration: InputDecoration(
        hintText: "Password",

        suffixIcon: IconButton(
          icon: Icon(
            showPassword ? Icons.visibility : Icons.visibility_off,
            color: Colors.white54,
          ),
          onPressed: () {
            setState(() {
              showPassword = !showPassword;
            });
          },
        ),

        hintStyle: TextStyle(
          color: Colors.white.withOpacity(0.6),
        ),

        filled: true,
        fillColor: Colors.black.withOpacity(0.35),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Colors.white.withOpacity(0.15),
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Color(0xFF1D4ED8),
            width: 2,
          ),
        ),
      ),
    );
  }

  Widget glowingButton() {
    return GestureDetector(
      onTap: () {
        if (!isLoading) {
          login();
        }
      },

      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),

        width: double.infinity,
        height: 54,

        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFF1D4ED8),
              Color(0xFF06B6D4),
            ],
          ),

          borderRadius: BorderRadius.circular(14),

          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1D4ED8).withOpacity(0.6),
              blurRadius: 40,
              spreadRadius: -8,
            )
          ],
        ),

        child: Center(
          child: isLoading
              ? const CircularProgressIndicator(color: Colors.white)
              : const Text(
                  "LOGIN",
                  style: TextStyle(
                    fontSize: 16,
                    letterSpacing: 1.6,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
        ),
      ),
    );
  }

  Widget glowBlob(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            Colors.blue.withOpacity(0.25),
            Colors.transparent,
          ],
        ),
      ),
    );
  }
}