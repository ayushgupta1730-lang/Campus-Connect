import 'dart:ui';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TaskScreen extends StatefulWidget {
  const TaskScreen({super.key});

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {

  List<Map<String, dynamic>> tasks = [];
  final TextEditingController taskController = TextEditingController();

  /// 🔥 LOAD TASKS WHEN SCREEN OPENS
  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  /// 💾 SAVE TASKS
  Future<void> saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    String encodedData = jsonEncode(tasks);
    await prefs.setString("tasks", encodedData);
  }

  /// 📥 LOAD TASKS
  Future<void> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString("tasks");

    if (data != null) {
      setState(() {
        tasks = List<Map<String, dynamic>>.from(jsonDecode(data));
      });
    }
  }

  void addTask() {
    if (taskController.text.trim().isEmpty) return;

    setState(() {
      tasks.add({
        "title": taskController.text.trim(),
        "isDone": false,
      });
    });

    taskController.clear();
    saveTasks(); // ✅ SAVE
  }

  void toggleTask(int index) {
    setState(() {
      tasks[index]["isDone"] = !tasks[index]["isDone"];
    });

    saveTasks(); // ✅ SAVE
  }

  void deleteTask(int index) {
    setState(() {
      tasks.removeAt(index);
    });

    saveTasks(); // ✅ SAVE
  }

  int get completedTasks =>
      tasks.where((task) => task["isDone"]).length;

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
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: SafeArea(
          child: Column(
            children: [

              /// 🔝 HEADER
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [

                    /// ⬅️ BACK + TITLE
                    Row(
                      children: [
                        IconButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.arrow_back,
                              color: Colors.white),
                        ),

                        const Text(
                          "Task Manager",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    /// 📊 COUNT
                    Text(
                      "$completedTasks/${tasks.length}",
                      style: const TextStyle(
                        color: Colors.blueAccent,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),

              /// 📊 PROGRESS BAR
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: LinearProgressIndicator(
                  value: tasks.isEmpty
                      ? 0
                      : completedTasks / tasks.length,
                  backgroundColor: Colors.white10,
                  color: Colors.blueAccent,
                  minHeight: 6,
                ),
              ),

              const SizedBox(height: 20),

              /// ➕ ADD TASK
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color:
                              Colors.blueAccent.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [

                          Expanded(
                            child: TextField(
                              controller: taskController,
                              style: const TextStyle(
                                  color: Colors.white),
                              decoration: const InputDecoration(
                                hintText: "Add a task...",
                                hintStyle: TextStyle(
                                    color: Colors.white54),
                                border: InputBorder.none,
                              ),
                            ),
                          ),

                          IconButton(
                            onPressed: addTask,
                            icon: const Icon(Icons.add,
                                color: Colors.blueAccent),
                          )
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              /// 📋 TASK LIST
              Expanded(
                child: tasks.isEmpty
                    ? const Center(
                        child: Text(
                          "No tasks yet 🚀",
                          style:
                              TextStyle(color: Colors.white54),
                        ),
                      )
                    : ListView.builder(
                        itemCount: tasks.length,
                        itemBuilder: (context, index) {
                          final task = tasks[index];

                          return Padding(
                            padding:
                                const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8),
                            child: ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(20),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(
                                    sigmaX: 8, sigmaY: 8),
                                child: Container(
                                  padding:
                                      const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white
                                        .withOpacity(0.05),
                                    borderRadius:
                                        BorderRadius.circular(20),
                                    border: Border.all(
                                      color: task["isDone"]
                                          ? Colors.greenAccent
                                          : Colors.blueAccent
                                              .withOpacity(0.3),
                                    ),
                                  ),

                                  child: Row(
                                    children: [

                                      Checkbox(
                                        value: task["isDone"],
                                        onChanged: (_) =>
                                            toggleTask(index),
                                        activeColor:
                                            Colors.greenAccent,
                                      ),

                                      Expanded(
                                        child: Text(
                                          task["title"],
                                          style: TextStyle(
                                            color: Colors.white,
                                            decoration: task[
                                                    "isDone"]
                                                ? TextDecoration
                                                    .lineThrough
                                                : null,
                                          ),
                                        ),
                                      ),

                                      IconButton(
                                        icon: const Icon(
                                            Icons.delete,
                                            color: Colors.red),
                                        onPressed: () =>
                                            deleteTask(index),
                                      )
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}