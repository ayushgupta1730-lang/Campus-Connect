import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'chat_screen.dart';
import 'discover_users_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {

  List<Map<String, dynamic>> chats = [];
  bool isLoading = true;

  String myName = "";
  String myId = "";

  @override
  void initState() {
    super.initState();
    loadChats();
  }

  /// 🔥 LOAD CHATS
  Future<void> loadChats() async {
    final prefs = await SharedPreferences.getInstance();

    myName = (prefs.getString("name") ?? "").trim().toLowerCase();
    myId = prefs.getString("studentId") ?? "";

    List<String>? stored = prefs.getStringList("recent_chats");

    if (stored != null && stored.isNotEmpty) {

      List<Map<String, dynamic>> tempChats = stored
          .map((e) => jsonDecode(e) as Map<String, dynamic>)
          .where((chat) {

            final chatName =
                (chat["name"] ?? "").toString().trim().toLowerCase();

            final chatId = chat["studentId"] ?? "";

            /// ✅ REMOVE SELF
            return chatName != myName && chatId != myId;
          })
          .toList();

      tempChats = tempChats.reversed.toList();

      setState(() {
        chats = tempChats;
        isLoading = false;
      });

    } else {
      setState(() {
        chats = [];
        isLoading = false;
      });
    }
  }

  /// 🔥 SAFE NAVIGATION
  void openChat(Map<String, dynamic> chat) {

    String email = chat["email"] ?? "";

    print("👉 Opening chat with: $email");

    /// ❌ FIX: EMAIL MISSING
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Chat data corrupted. Please re-add user.")),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(receiverEmail: email),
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
        title: const Text("Chats"),
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blueAccent,
        child: const Icon(Icons.search),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const DiscoverUsersScreen(),
            ),
          );

          loadChats();
        },
      ),

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Colors.blueAccent,
              ),
            )
          : chats.isEmpty
              ? const Center(
                  child: Text(
                    "No chats yet",
                    style: TextStyle(color: Colors.white54),
                  ),
                )
              : ListView.builder(
                  itemCount: chats.length,
                  itemBuilder: (context, index) {

                    final chat = chats[index];

                    /// 🖼️ PROFILE IMAGE
                    Widget avatar;
                    if (chat["imagePath"] != null &&
                        chat["imagePath"] != "") {
                      avatar = CircleAvatar(
                        radius: 22,
                        backgroundImage:
                            FileImage(File(chat["imagePath"])),
                      );
                    } else {
                      avatar = const CircleAvatar(
                        backgroundColor: Colors.blueAccent,
                        child: Icon(Icons.person, color: Colors.white),
                      );
                    }

                    return ListTile(
                      leading: avatar,

                      title: Text(
                        chat["name"] ?? "Unknown",
                        style: const TextStyle(color: Colors.white),
                      ),

                      subtitle: Text(
                        chat["lastMessage"] ?? "",
                        style: const TextStyle(color: Colors.white54),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),

                      trailing: Text(
                        chat["time"] != null
                            ? chat["time"].toString().substring(11, 16)
                            : "",
                        style: const TextStyle(
                          color: Colors.white38,
                          fontSize: 12,
                        ),
                      ),

                      onTap: () => openChat(chat),
                    );
                  },
                ),
    );
  }
}