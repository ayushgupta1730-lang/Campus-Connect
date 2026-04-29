import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/particle_background.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  @override
  void initState() {
    super.initState();
    checkDailyForm();
  }

  /// 🔥 11:11 PM LOGIC (FINAL)
  Future<void> checkDailyForm() async {
    final prefs = await SharedPreferences.getInstance();

    DateTime now = DateTime.now();

    /// ⏰ CHECK IF AFTER 11:11 PM
    bool isAfter1111 =
        now.hour > 23 || (now.hour == 23 && now.minute >= 11);

    /// 📅 FORMAT DATES
    String today =
        now.toIso8601String().split("T")[0];

    String yesterday = now
        .subtract(const Duration(days: 1))
        .toIso8601String()
        .split("T")[0];

    /// 🎯 DECIDE TARGET DATE
    String targetDate = isAfter1111 ? today : yesterday;
    print("CHECK FORM RUNNING");

    String? last = prefs.getString("last_form_date");

    /// 🚀 SHOW FORM IF NOT FILLED
    if (last != targetDate) {
      Future.delayed(Duration.zero, () {
        Navigator.pushReplacementNamed(context, "/daily-form");
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,

      body: Stack(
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
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                const Text(
                  "Welcome to",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 18,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  "CampusConnect 🚀",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 30),

                /// 🔥 LOGOUT BUTTON (UNCHANGED)
                ElevatedButton(
                  onPressed: () async {
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.remove("token");

                    Navigator.pushReplacementNamed(context, "/login");
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1D4ED8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 30, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "LOGOUT",
                    style: TextStyle(
                      letterSpacing: 1.2,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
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