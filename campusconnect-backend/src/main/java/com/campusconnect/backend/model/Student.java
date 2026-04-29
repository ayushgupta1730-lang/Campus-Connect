package com.campusconnect.backend.model;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "students")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Student {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String fullName;

    @Column(nullable = false, unique = true)
    private String email;

    @Column(nullable = false, unique = true)
    private String studentId;

    @JsonIgnore
    @Column(nullable = false)
    private String password;

    private String branch;

    private Integer semester;

    /// 🔥 NEW FIELD (FOR PROFILE IMAGE)
    private String profileImage;

    @Column(nullable = false)
    private boolean verified = false;

    @Column(nullable = false)
    private String role = "USER";

    private LocalDateTime createdAt;

    // 🔐 Verification OTP
    @JsonIgnore
    private String verificationOtp;

    @JsonIgnore
    private LocalDateTime verificationOtpExpiry;

    // 🔐 Password Reset OTP
    @JsonIgnore
    private String resetOtp;

    @JsonIgnore
    private LocalDateTime resetOtpExpiry;

    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
    }
}