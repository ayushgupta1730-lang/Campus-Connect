package com.campusconnect.backend.repository;

import com.campusconnect.backend.model.Message;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface MessageRepository extends JpaRepository<Message, Long> {

    List<Message> findBySenderEmailAndReceiverEmailOrReceiverEmailAndSenderEmail(
            String sender, String receiver,
            String receiver2, String sender2
    );
}