import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {

  final TextEditingController otpController = TextEditingController();
  final TextEditingController studentIdController = TextEditingController();

  // 🔥 OTP BOX CONTROLLERS
  final List<TextEditingController> otpFields =
  List.generate(6, (_) => TextEditingController());

  int seconds = 300;
  Timer? timer;

  bool isLoading = false;

  final String baseUrl = "http://10.0.2.2:8082";

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  void startTimer() {
    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (seconds == 0) {
        timer.cancel();
      } else {
        setState(() {
          seconds--;
        });
      }
    });
  }

  String get timerText {
    int min = seconds ~/ 60;
    int sec = seconds % 60;
    return "$min:${sec.toString().padLeft(2, '0')}";
  }

  // 🔥 BUILD OTP STRING FROM BOXES
  String getOtp() {
    return otpFields.map((e) => e.text).join();
  }

  Future<void> verifyOtp() async {

    String otp = getOtp();
    String studentId = studentIdController.text.trim();

    if (otp.isEmpty || studentId.isEmpty) {
      showMessage("Enter all fields");
      return;
    }

    setState(() => isLoading = true);

    try {

      final response = await http.post(
        Uri.parse("$baseUrl/api/auth/verify-otp"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "studentId": studentId,
          "otp": otp
        }),
      );

      setState(() => isLoading = false);

      if (response.statusCode == 200) {
        showMessage("Account verified. Login now");
        Navigator.pushReplacementNamed(context, "/login");
      } else {
        showMessage(response.body);
      }

    } catch (e) {
      setState(() => isLoading = false);
      showMessage("Server error");
    }
  }

  Future<void> resendOtp() async {

    String studentId = studentIdController.text.trim();

    if (studentId.isEmpty) {
      showMessage("Enter Student ID");
      return;
    }

    try {
      await http.post(
        Uri.parse("$baseUrl/api/auth/resend-otp"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "studentId": studentId,
          "otp": ""
        }),
      );

      setState(() {
        seconds = 300;
      });

      startTimer();
      showMessage("OTP resent");

    } catch (e) {
      showMessage("Error resending OTP");
    }
  }

  void showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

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
  void dispose() {
    timer?.cancel();
    otpController.dispose();
    studentIdController.dispose();
    for (var c in otpFields) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.black,

      body: Stack(
        children: [

          backButton(context),

          Center(
            child: Padding(
              padding: const EdgeInsets.all(30),

              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

                  const Text(
                    "Verify OTP",
                    style: TextStyle(
                      fontSize: 28,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 30),

                  TextField(
                    controller: studentIdController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: "Student ID",
                      hintStyle: TextStyle(color: Colors.white54),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 🔥 NEW OTP BOXES (AUTO MOVE)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(6, (index) {
                      return SizedBox(
                        width: 45,
                        child: TextField(
                          controller: otpFields[index],
                          textAlign: TextAlign.center,
                          maxLength: 1,
                          style: const TextStyle(color: Colors.white, fontSize: 18),
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            counterText: "",
                            enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Colors.white30),
                            ),
                            focusedBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFF06B6D4)),
                            ),
                          ),
                          onChanged: (value) {
                            if (value.isNotEmpty && index < 5) {
                              FocusScope.of(context).nextFocus();
                            } else if (value.isEmpty && index > 0) {
                              FocusScope.of(context).previousFocus();
                            }
                          },
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    "Time left: $timerText",
                    style: const TextStyle(color: Colors.white),
                  ),

                  const SizedBox(height: 30),

                  ElevatedButton(
                    onPressed: verifyOtp,
                    child: isLoading
                        ? const CircularProgressIndicator()
                        : const Text("Verify"),
                  ),

                  const SizedBox(height: 20),

                  TextButton(
                    onPressed: seconds == 0 ? resendOtp : null,
                    child: Text(
                      seconds == 0 ? "Resend OTP" : "Resend in $timerText",
                      style: const TextStyle(color: Colors.cyan),
                    ),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}