package com.campusconnect.backend.email;

import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.stereotype.Service;

@Service
public class EmailService {

    private final JavaMailSender mailSender;

    public EmailService(JavaMailSender mailSender) {
        this.mailSender = mailSender;
    }

    public void sendOtpEmail(String toEmail, String otp) {

        try {
            SimpleMailMessage message = new SimpleMailMessage();
            message.setTo(toEmail);
            message.setSubject("CampusConnect - Email Verification Code");

            message.setText(
                    "Hello,\n\n" +
                            "Your verification code is: " + otp + "\n\n" +
                            "Valid for 10 minutes.\n\n" +
                            "If you didn't request this, ignore.\n\n" +
                            "CampusConnect Team"
            );

            mailSender.send(message);

            System.out.println("✅ EMAIL SENT TO: " + toEmail);

        } catch (Exception e) {
            System.out.println("❌ EMAIL FAILED: " + e.getMessage());
            throw new RuntimeException("Email sending failed");
        }
    }
}