package com.campusconnect.backend.controller;

import com.campusconnect.backend.model.Student;
import com.campusconnect.backend.repository.StudentRepository;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api")
public class StudentController {

    private final StudentRepository studentRepository;

    public StudentController(StudentRepository studentRepository) {
        this.studentRepository = studentRepository;
    }

    /// 🔹 PROFILE API
    @GetMapping("/student/me")
    public ResponseEntity<?> getMyProfile() {

        String email = SecurityContextHolder
                .getContext()
                .getAuthentication()
                .getName();

        Student student = studentRepository
                .findByEmail(email)
                .orElseThrow(() -> new RuntimeException("User not found"));

        return ResponseEntity.ok(student);
    }

    /// 🔥 FINAL USERS API (OPTIMIZED)
    @GetMapping("/users")
    public ResponseEntity<?> getAllUsers() {

        String currentUserEmail = SecurityContextHolder
                .getContext()
                .getAuthentication()
                .getName();

        // ✅ DB LEVEL FILTER (BEST PRACTICE)
        List<Student> students =
                studentRepository.findByVerifiedTrueAndEmailNot(currentUserEmail);

        // ✅ Convert to DTO
        List<UserResponse> response = students.stream()
                .map(s -> new UserResponse(
                        s.getFullName(),
                        s.getEmail(),
                        s.getBranch(),
                        s.getSemester(),
                        s.getProfileImage()
                ))
                .collect(Collectors.toList());

        return ResponseEntity.ok(response);
    }

    /// 🔥 DTO CLASS
    static class UserResponse {
        public String fullName;
        public String email;
        public String branch;
        public Integer semester;
        public String profileImage;

        public UserResponse(String fullName,
                            String email,
                            String branch,
                            Integer semester,
                            String profileImage) {
            this.fullName = fullName;
            this.email = email;
            this.branch = branch;
            this.semester = semester;
            this.profileImage = profileImage;
        }
    }
}