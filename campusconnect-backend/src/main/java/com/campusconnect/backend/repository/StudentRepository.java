package com.campusconnect.backend.repository;

import com.campusconnect.backend.model.Student;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface StudentRepository extends JpaRepository<Student, Long> {

    // 🔹 Find student by email
    Optional<Student> findByEmail(String email);

    // 🔹 Check if email exists
    boolean existsByEmail(String email);

    // 🔥 NEW: Get only VERIFIED users except current user
    List<Student> findByVerifiedTrueAndEmailNot(String email);
}