import 'dart:convert';
import 'package:stomp_dart_client/stomp_dart_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SocketService {
  late StompClient stompClient;

  Function(dynamic message)? onMessageReceived;

  Future<void> connect() async {
    final prefs = await SharedPreferences.getInstance();
    String myEmail = prefs.getString("email") ?? "";

    stompClient = StompClient(
      config: StompConfig(
        url: 'ws://10.0.2.2:8082/ws', // 🔥 FIXED (NO http, NO sockJS)
        onConnect: (frame) {
          print("✅ Connected to WebSocket");

          stompClient.subscribe(
            destination: '/topic/messages/$myEmail',
            callback: (frame) {
              if (frame.body != null) {
                final data = jsonDecode(frame.body!);
                print("📩 Message received: $data");

                if (onMessageReceived != null) {
                  onMessageReceived!(data);
                }
              }
            },
          );
        },
        onWebSocketError: (error) => print("❌ WS Error: $error"),
        onStompError: (frame) => print("❌ STOMP Error: ${frame.body}"),
      ),
    );

    stompClient.activate();
  }

  void sendMessage({
    required String sender,
    required String receiver,
    required String content,
  }) {
    stompClient.send(
      destination: '/app/chat.send',
      body: jsonEncode({
        "sender": sender,
        "receiver": receiver,
        "content": content,
      }),
    );
  }

  void disconnect() {
    stompClient.deactivate();
  }
}