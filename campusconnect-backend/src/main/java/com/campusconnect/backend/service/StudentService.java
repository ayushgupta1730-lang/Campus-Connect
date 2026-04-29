package com.campusconnect.backend.service;

import com.campusconnect.backend.model.Student;
import com.campusconnect.backend.repository.StudentRepository;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import com.campusconnect.backend.email.EmailService;

import java.time.LocalDateTime;

@Service
public class StudentService {

    private final StudentRepository studentRepository;
    private final PasswordEncoder passwordEncoder;
    private final EmailService emailService;

    public StudentService(StudentRepository studentRepository,
                          PasswordEncoder passwordEncoder,
                          EmailService emailService) {
        this.studentRepository = studentRepository;
        this.passwordEncoder = passwordEncoder;
        this.emailService = emailService;
    }

    // 🔹 REGISTER
    public Student registerStudent(String fullName,
                                   String studentId,
                                   String password) {

        String email = studentId + "@geu.ac.in";

        if (studentRepository.existsByEmail(email)) {
            throw new RuntimeException("Student already registered");
        }

        validatePassword(password);

        String otp = generateOtp();

        Student student = Student.builder()
                .fullName(fullName)
                .studentId(studentId)
                .email(email)
                .password(passwordEncoder.encode(password))
                .verified(false)
                .verificationOtp(otp)
                .verificationOtpExpiry(LocalDateTime.now().plusMinutes(10))
                .role("USER")
                .build();

        Student savedStudent = studentRepository.save(student);

        emailService.sendOtpEmail(email, otp);

        return savedStudent;
    }

    // 🔥 FIXED LOGIN (REAL DATABASE LOGIN)
    public Student login(String studentId, String password) {

        String email = studentId + "@geu.ac.in";

        Student student = studentRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("User not found"));

        if (!student.isVerified()) {
            throw new RuntimeException("Account not verified");
        }

        if (!passwordEncoder.matches(password, student.getPassword())) {
            throw new RuntimeException("Incorrect password");
        }

        return student;
    }

    // 🔹 VERIFY OTP
    public void verifyOtp(String studentId, String otp) {

        String email = studentId + "@geu.ac.in";

        Student student = studentRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("Student not found"));

        if (student.isVerified()) {
            throw new RuntimeException("Account already verified");
        }

        if (student.getVerificationOtp() == null ||
                !student.getVerificationOtp().equals(otp)) {
            throw new RuntimeException("Invalid OTP");
        }

        if (student.getVerificationOtpExpiry() == null ||
                student.getVerificationOtpExpiry().isBefore(LocalDateTime.now())) {
            throw new RuntimeException("OTP expired. Please request a new one.");
        }

        student.setVerified(true);
        student.setVerificationOtp(null);
        student.setVerificationOtpExpiry(null);

        studentRepository.save(student);
    }

    // 🔹 RESEND OTP
    public void resendOtp(String studentId) {

        String email = studentId + "@geu.ac.in";

        Student student = studentRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("Student not found"));

        if (student.isVerified()) {
            throw new RuntimeException("Account already verified");
        }

        String newOtp = generateOtp();

        student.setVerificationOtp(newOtp);
        student.setVerificationOtpExpiry(LocalDateTime.now().plusMinutes(10));

        studentRepository.save(student);

        emailService.sendOtpEmail(email, newOtp);
    }

    // 🔹 FORGOT PASSWORD
    public void forgotPassword(String studentId) {

        String email = studentId + "@geu.ac.in";

        Student student = studentRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("Student not found"));

        String otp = generateOtp();

        student.setResetOtp(otp);
        student.setResetOtpExpiry(LocalDateTime.now().plusMinutes(10));

        studentRepository.save(student);

        emailService.sendOtpEmail(email, otp);
    }

    // 🔹 RESET PASSWORD
    public void resetPassword(String studentId, String otp, String newPassword) {

        String email = studentId + "@geu.ac.in";

        Student student = studentRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("Student not found"));

        if (student.getResetOtp() == null ||
                !student.getResetOtp().equals(otp)) {
            throw new RuntimeException("Invalid OTP");
        }

        if (student.getResetOtpExpiry() == null ||
                student.getResetOtpExpiry().isBefore(LocalDateTime.now())) {
            throw new RuntimeException("OTP expired");
        }

        validatePassword(newPassword);

        student.setPassword(passwordEncoder.encode(newPassword));
        student.setResetOtp(null);
        student.setResetOtpExpiry(null);

        studentRepository.save(student);
    }

    private void validatePassword(String password) {

        String pattern =
                "^(?=.*[a-z])" +
                        "(?=.*[A-Z])" +
                        "(?=.*\\d)" +
                        "(?=.*[@$!%*?&])" +
                        ".{8,}$";

        if (!password.matches(pattern)) {
            throw new RuntimeException(
                    "Password must be at least 8 characters long and include uppercase, lowercase, number, and special character."
            );
        }
    }

    private String generateOtp() {
        return String.valueOf((int) (Math.random() * 900000) + 100000);
    }
}