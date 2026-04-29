package com.campusconnect.backend.controller;

import com.campusconnect.backend.dto.ChatMessage;
import com.campusconnect.backend.model.Message;
import com.campusconnect.backend.service.ChatService;
import org.springframework.messaging.handler.annotation.MessageMapping;
import org.springframework.messaging.handler.annotation.Payload;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/chat")
public class ChatController {

    private final ChatService chatService;
    private final SimpMessagingTemplate messagingTemplate;

    public ChatController(ChatService chatService,
                          SimpMessagingTemplate messagingTemplate) {
        this.chatService = chatService;
        this.messagingTemplate = messagingTemplate;
    }

    /// 🔥 REAL-TIME SEND
    @MessageMapping("/chat.send")
    public void sendMessage(@Payload ChatMessage chatMessage) {

        // ✅ Save in DB
        Message saved = chatService.saveMessage(
                chatMessage.getSender(),
                chatMessage.getReceiver(),
                chatMessage.getContent()
        );

        // ✅ SEND TO RECEIVER
        messagingTemplate.convertAndSend(
                "/topic/messages/" + chatMessage.getReceiver(),
                saved
        );

        // 🔥 VERY IMPORTANT: SEND BACK TO SENDER ALSO
        messagingTemplate.convertAndSend(
                "/topic/messages/" + chatMessage.getSender(),
                saved
        );
    }

    /// 📜 GET OLD CHAT
    @GetMapping("/{receiverEmail}")
    public List<Message> getChat(
            @RequestParam String senderEmail,
            @PathVariable String receiverEmail
    ) {
        return chatService.getChat(senderEmail, receiverEmail);
    }
}