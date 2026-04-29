import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../services/socket_service.dart';

class ChatScreen extends StatefulWidget {
  final String receiverEmail;

  const ChatScreen({super.key, required this.receiverEmail});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {

  final TextEditingController controller = TextEditingController();
  final ScrollController scrollController = ScrollController();
  final SocketService socketService = SocketService();

  List<Map<String, dynamic>> messages = [];

  String myEmail = "";

  @override
  void initState() {
    super.initState();
    init();
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();

    myEmail = (prefs.getString("email") ?? "")
        .trim()
        .toLowerCase();

    await fetchOldMessages(); // ✅ LOAD FROM DATABASE

    String receiver = widget.receiverEmail.trim().toLowerCase();

    socketService.onMessageReceived = (msg) {

      String sender =
          (msg["sender"] ?? msg["senderEmail"] ?? "")
              .toString()
              .trim()
              .toLowerCase();

      String receiverMsg =
          (msg["receiver"] ?? msg["receiverEmail"] ?? "")
              .toString()
              .trim()
              .toLowerCase();

      /// ✅ FILTER ONLY THIS CHAT
      if ((sender == receiver && receiverMsg == myEmail) ||
          (sender == myEmail && receiverMsg == receiver)) {

        setState(() {
          messages.add({
            "sender": sender,
            "receiver": receiverMsg,
            "content": msg["content"],
          });
        });

        scrollToBottom();
      }
    };

    await socketService.connect();
  }

  @override
  void dispose() {
    socketService.disconnect();
    super.dispose();
  }

  /// 🔥 FETCH FROM BACKEND (MAIN FIX)
  Future<void> fetchOldMessages() async {

    String sender = myEmail;
    String receiver = widget.receiverEmail.trim().toLowerCase();

    final url = Uri.parse(
      "http://10.0.2.2:8082/api/chat/$receiver?senderEmail=$sender"
    );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);

        setState(() {
          messages = data.map((msg) => {
            "sender": msg["senderEmail"].toString().toLowerCase(),
            "receiver": msg["receiverEmail"].toString().toLowerCase(),
            "content": msg["content"],
          }).toList();
        });

        scrollToBottom();

      } else {
        print("❌ Failed to load messages");
      }

    } catch (e) {
      print("❌ Error: $e");
    }
  }

  /// ✉️ SEND MESSAGE (NO DUPLICATE)
  void sendMessage() {
    String text = controller.text.trim();
    if (text.isEmpty) return;

    String sender = myEmail;
    String receiver = widget.receiverEmail.trim().toLowerCase();

    socketService.sendMessage(
      sender: sender,
      receiver: receiver,
      content: text,
    );

    controller.clear();
  }

  void scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 200), () {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          widget.receiverEmail,
          style: const TextStyle(color: Colors.white),
        ),
      ),

      body: Column(
        children: [

          /// 💬 CHAT
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.all(10),
              itemCount: messages.length,
              itemBuilder: (context, index) {

                final msg = messages[index];

                final isMe = msg["sender"] == myEmail;

                return Align(
                  alignment: isMe
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isMe
                          ? Colors.blueAccent
                          : Colors.white10,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(
                      msg["content"] ?? "",
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                );
              },
            ),
          ),

          /// ✍️ INPUT
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 10, vertical: 8),
            color: Colors.black,
            child: Row(
              children: [

                Expanded(
                  child: TextField(
                    controller: controller,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Type a message...",
                      hintStyle:
                          const TextStyle(color: Colors.white54),
                      filled: true,
                      fillColor: Colors.white10,
                      border: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding:
                          const EdgeInsets.symmetric(
                              horizontal: 15, vertical: 10),
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                GestureDetector(
                  onTap: sendMessage,
                  child: const CircleAvatar(
                    backgroundColor: Colors.blueAccent,
                    child: Icon(Icons.send, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}