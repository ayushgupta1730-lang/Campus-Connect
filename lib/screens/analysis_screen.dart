import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen>
    with SingleTickerProviderStateMixin {

  List<Map<String, dynamic>> data = [];
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    loadData();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _controller!.repeat();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> rawData = prefs.getStringList("dailyData") ?? [];

    setState(() {
      data = rawData
          .map((e) => Map<String, dynamic>.from(jsonDecode(e)))
          .toList();
    });
  }

  int getScore(String value) {
    value = value.toLowerCase();

    if (value.contains("yes") ||
        value.contains("high") ||
        value.contains("good") ||
        value.contains("excellent") ||
        value.contains("5+")) return 2;

    if (value.contains("partial") ||
        value.contains("medium") ||
        value.contains("okay") ||
        value.contains("average") ||
        value.contains("2-5")) return 1;

    return 0;
  }

  Map<String, double> analyze() {
    var last3Days = data.reversed.take(3).toList();

    double attendance = 0, focus = 0, productivity = 0, mood = 0;

    for (var day in last3Days) {
      var a = day["answers"];

      attendance += getScore(a["attendance"]);
      focus += getScore(a["focus"]);
      productivity += getScore(a["productivity"]);
      mood += getScore(a["mood"]);
    }

    return {
      "attendance": attendance / 3,
      "focus": focus / 3,
      "productivity": productivity / 3,
      "mood": mood / 3,
    };
  }

  String getInsight(Map<String, double> scores) {
    List<String> insights = [];

    if (scores["attendance"]! < 1) {
      insights.add("⚠️ Improve attendance consistency");
    } else {
      insights.add("✅ Strong attendance");
    }

    if (scores["focus"]! < 1) {
      insights.add("⚠️ Focus needs improvement");
    } else {
      insights.add("💪 Great focus levels");
    }

    if (scores["productivity"]! < 1) {
      insights.add("⚠️ Productivity is low");
    } else {
      insights.add("🚀 High productivity");
    }

    if (scores["mood"]! < 1) {
      insights.add("⚠️ Mood fluctuations detected");
    } else {
      insights.add("😊 Positive mood");
    }

    return insights.join("\n");
  }

  @override
  Widget build(BuildContext context) {

    /// 🔥 NOT ENOUGH DATA
    if (data.length < 3) {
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
            child: Column(
              children: [

                /// 🔙 BACK BUTTON
                Align(
                  alignment: Alignment.topLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),

                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [

                      /// 🔵 ANIMATED PROGRESS RING
                      AnimatedBuilder(
                        animation: _controller!,
                        builder: (_, __) {
                          return SizedBox(
                            width: 90,
                            height: 90,
                            child: CircularProgressIndicator(
                              value: data.length / 3,
                              strokeWidth: 6,
                              backgroundColor: Colors.white10,
                              color: Colors.blueAccent,
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 20),

                      Text(
                        "${(data.length / 3 * 100).toInt()}%",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 25),

                      const Text(
                        "Analyzing your pattern...",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 10),

                      const Text(
                        "We need 3 days of data\nKeep going 🚀",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white54),
                      ),

                      const SizedBox(height: 15),

                      Text(
                        "${data.length} / 3 days completed",
                        style: const TextStyle(
                          color: Colors.blueAccent,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final scores = analyze();
    final insight = getInsight(scores);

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
          child: Column(
            children: [

              /// 🔙 HEADER
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text(
                      "Performance Analysis",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: ListView(
                  children: [

                    buildCard("Attendance", scores["attendance"]!),
                    buildCard("Focus", scores["focus"]!),
                    buildCard("Productivity", scores["productivity"]!),
                    buildCard("Mood", scores["mood"]!),

                    const SizedBox(height: 20),

                    buildInsightCard(insight),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildCard(String title, double value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.blueAccent.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text(title, style: const TextStyle(color: Colors.white)),

                const SizedBox(height: 10),

                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: value / 2),
                  duration: const Duration(seconds: 1),
                  builder: (_, val, __) {
                    return LinearProgressIndicator(
                      value: val,
                      backgroundColor: Colors.white10,
                      color: Colors.blueAccent,
                      minHeight: 6,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildInsightCard(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.purpleAccent.withOpacity(0.4)),
            ),
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                height: 1.6,
              ),
            ),
          ),
        ),
      ),
    );
  }
}