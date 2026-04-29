import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/otp_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/reset_password_screen.dart';
import 'screens/main_screen.dart';   // 🔥 IMPORTANT
import 'screens/daily_form_screen.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const CampusConnect());
}

class CampusConnect extends StatelessWidget {
  const CampusConnect({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "CampusConnect",
      theme: AppTheme.darkTheme,

      initialRoute: "/",

      routes: {
        "/": (context) => const SplashScreen(),
        "/login": (context) => LoginScreen(),
        "/register": (context) => const RegisterScreen(),
        "/otp": (context) => const OtpScreen(),
        "/forgot-password": (context) => const ForgotPasswordScreen(),
        "/reset-password": (context) => const ResetPasswordScreen(),

        // 🔥 THIS IS THE MAIN FIX
        "/home": (context) => const MainScreen(),

        "/daily-form": (context) => const DailyFormScreen(),
      },
    );
  }
}