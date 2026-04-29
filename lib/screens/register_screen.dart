import '../widgets/particle_background.dart';
import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:ui';
import 'dart:convert';
import 'package:http/http.dart' as http;

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with TickerProviderStateMixin {

  late AnimationController controller;
  late AnimationController shakeController;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController studentIdController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool isLoading = false;
  bool showPassword = false;

  final String baseUrl = "http://10.0.2.2:8082";

  bool hasUpper = false;
  bool hasNumber = false;
  bool hasSpecial = false;
  bool hasLength = false;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 22),
    )..repeat();

    shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    passwordController.addListener(() {
      final password = passwordController.text;

      setState(() {
        hasUpper = password.contains(RegExp(r'[A-Z]'));
        hasNumber = password.contains(RegExp(r'[0-9]'));
        hasSpecial = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
        hasLength = password.length >= 8;
      });
    });
  }

  @override
  void dispose() {
    controller.dispose();
    shakeController.dispose();
    nameController.dispose();
    studentIdController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void triggerShake() {
    shakeController.forward(from: 0);
  }

  void showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.black87,
      ),
    );
  }

  Future<void> register() async {
    String name = nameController.text.trim();
    String studentId = studentIdController.text.trim();
    String password = passwordController.text.trim();

    if (name.isEmpty || studentId.isEmpty || password.isEmpty) {
      showMessage("All fields are required");
      triggerShake();
      return;
    }

    if (!(hasUpper && hasNumber && hasSpecial && hasLength)) {
      showMessage("Password does not meet requirements");
      triggerShake();
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api/auth/register"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "fullName": name,
          "studentId": studentId,
          "password": password
        }),
      );

      setState(() => isLoading = false);

      if (response.statusCode == 200) {
        showMessage("OTP sent to your GEU email");
        Navigator.pushNamed(context, "/otp");
      } else {
        String error = response.body.toLowerCase();

        if (error.contains("already")) {
          triggerShake();
          showMessage("You are already registered. Please login.");
        } else {
          showMessage(response.body);
        }
      }
    } catch (e) {
      setState(() => isLoading = false);
      triggerShake();
      showMessage("Server connection failed");
    }
  }

  // 🔥 BACK BUTTON (ADDED)
  Widget backButton(BuildContext context) {
    return Positioned(
      top: 50,
      left: 20,
      child: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withOpacity(0.1),
            ),
          ),
          child: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 18,
          ),
        ),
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

                backButton(context), // 🔥 ADDED HERE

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
                  child: AnimatedBuilder(
                    animation: shakeController,
                    builder: (context, child) {
                      double offset = sin(shakeController.value * pi * 4) * 8;

                      return Transform.translate(
                        offset: Offset(offset, 0),
                        child: child,
                      );
                    },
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
                                "Create Account",
                                style: TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                ),
                              ),

                              const SizedBox(height: 25),

                              textField(nameController, "Full Name"),

                              const SizedBox(height: 15),

                              studentIdField(),

                              const SizedBox(height: 15),

                              passwordField(),

                              const SizedBox(height: 10),

                              passwordRules(),

                              const SizedBox(height: 25),

                              registerButton(),

                              const SizedBox(height: 10),

                              TextButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                },
                                child: const Text(
                                  "Already have an account? Login",
                                  style: TextStyle(color: Color(0xFF06B6D4)),
                                ),
                              )
                            ],
                          ),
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

  Widget textField(TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
        filled: true,
        fillColor: Colors.black.withOpacity(0.35),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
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
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
        filled: true,
        fillColor: Colors.black.withOpacity(0.35),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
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
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
        filled: true,
        fillColor: Colors.black.withOpacity(0.35),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget passwordRules() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        rule("At least 8 characters", hasLength),
        rule("One uppercase letter", hasUpper),
        rule("One number", hasNumber),
        rule("One special character", hasSpecial),
      ],
    );
  }

  Widget rule(String text, bool valid) {
    return Row(
      children: [
        Icon(
          valid ? Icons.check_circle : Icons.radio_button_unchecked,
          color: valid ? Colors.greenAccent : Colors.white38,
          size: 18,
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(
            color: valid ? Colors.greenAccent : Colors.white54,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget registerButton() {
    return GestureDetector(
      onTap: () {
        if (!isLoading) register();
      },
      child: Container(
        width: double.infinity,
        height: 50,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFF1D4ED8),
              Color(0xFF06B6D4),
            ],
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: isLoading
              ? const CircularProgressIndicator(color: Colors.white)
              : const Text(
            "REGISTER",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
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