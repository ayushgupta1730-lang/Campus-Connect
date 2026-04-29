import 'dart:ui';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DailyFormScreen extends StatefulWidget {
  const DailyFormScreen({super.key});

  @override
  State<DailyFormScreen> createState() => _DailyFormScreenState();
}

class _DailyFormScreenState extends State<DailyFormScreen> {

  Map<String, String> answers = {};

  final List<Map<String, dynamic>> questions = [
    {"key": "attendance", "question": "Did you attend your classes today?", "options": ["Yes", "Partially", "No"]},
    {"key": "study", "question": "How much did you study today?", "options": ["0-2 hours", "2-5 hours", "5+ hours"]},
    {"key": "focus", "question": "How was your focus while studying?", "options": ["Low", "Medium", "High"]},
    {"key": "productivity", "question": "How productive were you today?", "options": ["Low", "Medium", "High"]},
    {"key": "tasks", "question": "Did you complete your planned tasks today?", "options": ["Yes", "Partially", "No"]},
    {"key": "time", "question": "How well did you manage your time today?", "options": ["Poor", "Average", "Excellent"]},
    {"key": "mood", "question": "How was your overall mood today?", "options": ["Bad", "Okay", "Good"]},
  ];

  Future<void> submitForm() async {

    if (answers.length < questions.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please answer all questions")),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();

    DateTime now = DateTime.now();
    bool isAfter10PM = now.hour >= 22;

    String today = now.toIso8601String().split("T")[0];
    String yesterday = now.subtract(const Duration(days: 1)).toIso8601String().split("T")[0];

    String targetDate = isAfter10PM ? today : yesterday;

    await prefs.setString("last_form_date", targetDate);

    List<String> existingData = prefs.getStringList("dailyData") ?? [];

    existingData.add(jsonEncode({
      "date": targetDate,
      "answers": answers
    }));

    await prefs.setStringList("dailyData", existingData);

    Navigator.pushReplacementNamed(context, "/home");
  }

  void selectOption(String key, String value) {
    setState(() {
      answers[key] = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text("Daily Check-In", style: TextStyle(color: Colors.white, fontSize: 22)),
            const SizedBox(height: 20),

            ...questions.map((q) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(q["question"], style: const TextStyle(color: Colors.white)),
                  Wrap(
                    children: (q["options"] as List).map((opt) {
                      return ChoiceChip(
                        label: Text(opt),
                        selected: answers[q["key"]] == opt,
                        onSelected: (_) => selectOption(q["key"], opt),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20)
                ],
              );
            }),

            ElevatedButton(
              onPressed: submitForm,
              child: const Text("Submit"),
            )
          ],
        ),
      ),
    );
  }
}