package com.campusconnect.backend.service;

import com.campusconnect.backend.model.Message;
import com.campusconnect.backend.repository.MessageRepository;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class ChatService {

    private final MessageRepository messageRepository;

    public ChatService(MessageRepository messageRepository) {
        this.messageRepository = messageRepository;
    }

    public Message saveMessage(String sender, String receiver, String content) {
        Message msg = Message.builder()
                .senderEmail(sender)
                .receiverEmail(receiver)
                .content(content)
                .build();

        return messageRepository.save(msg);
    }

    public List<Message> getChat(String user1, String user2) {
        return messageRepository
                .findBySenderEmailAndReceiverEmailOrReceiverEmailAndSenderEmail(
                        user1, user2, user1, user2
                );
    }
}