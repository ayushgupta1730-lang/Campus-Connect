package com.campusconnect.backend.dto;

import lombok.Data;

@Data
public class ResetPasswordRequest {

    private String studentId;
    private String otp;
    private String newPassword;
}