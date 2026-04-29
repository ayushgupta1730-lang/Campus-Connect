package com.campusconnect.backend.dto;

import lombok.Data;

@Data
public class VerifyOtpRequest {

    private String studentId;
    private String otp;
}