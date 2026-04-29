package com.campusconnect.backend.controller;

import com.campusconnect.backend.dto.LoginRequest;
import com.campusconnect.backend.dto.LoginResponse;
import com.campusconnect.backend.dto.RegisterRequest;
import com.campusconnect.backend.dto.VerifyOtpRequest;
import com.campusconnect.backend.dto.ResetPasswordRequest;
import com.campusconnect.backend.model.Student;
import com.campusconnect.backend.service.StudentService;
import com.campusconnect.backend.util.JwtUtil;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final StudentService studentService;
    private final JwtUtil jwtUtil;

    public AuthController(StudentService studentService,
                          JwtUtil jwtUtil) {
        this.studentService = studentService;
        this.jwtUtil = jwtUtil;
    }

    // 🔹 REGISTER
    @PostMapping("/register")
    public ResponseEntity<?> register(@RequestBody RegisterRequest request) {
        try {

            studentService.registerStudent(
                    request.getFullName(),
                    request.getStudentId(),
                    request.getPassword()
            );

            return ResponseEntity.ok(
                    "Registration successful. OTP has been sent to your GEU email."
            );

        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    // 🔹 LOGIN
    @PostMapping("/login")
    public ResponseEntity<?> login(@RequestBody LoginRequest request) {

        try {
            Student student = studentService.login(
                    request.getStudentId(),
                    request.getPassword()
            );

            String token = jwtUtil.generateToken(student.getEmail());

            return ResponseEntity.ok(new LoginResponse(token));

        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    // 🔹 VERIFY OTP
    @PostMapping("/verify-otp")
    public ResponseEntity<?> verifyOtp(@RequestBody VerifyOtpRequest request) {

        try {
            studentService.verifyOtp(
                    request.getStudentId(),
                    request.getOtp()
            );

            return ResponseEntity.ok(
                    "Account verified successfully. You can now login."
            );

        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    // 🔹 RESEND OTP
    @PostMapping("/resend-otp")
    public ResponseEntity<?> resendOtp(@RequestBody VerifyOtpRequest request) {

        try {
            studentService.resendOtp(request.getStudentId());

            return ResponseEntity.ok(
                    "OTP has been resent to your GEU email."
            );

        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    // 🔹 FORGOT PASSWORD
    @PostMapping("/forgot-password")
    public ResponseEntity<?> forgotPassword(@RequestBody VerifyOtpRequest request) {

        try {
            studentService.forgotPassword(request.getStudentId());

            return ResponseEntity.ok(
                    "Password reset OTP has been sent to your GEU email."
            );

        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    // 🔹 RESET PASSWORD
    @PostMapping("/reset-password")
    public ResponseEntity<?> resetPassword(@RequestBody ResetPasswordRequest request) {

        try {
            studentService.resetPassword(
                    request.getStudentId(),
                    request.getOtp(),
                    request.getNewPassword()
            );

            return ResponseEntity.ok("Password reset successful");

        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }
}