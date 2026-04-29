package com.campusconnect.backend.controller;

import com.campusconnect.backend.model.Post;
import com.campusconnect.backend.repository.PostRepository;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/posts")
public class PostController {

    private final PostRepository postRepository;

    public PostController(PostRepository postRepository) {
        this.postRepository = postRepository;
    }

    // 🔹 Create Post (Authenticated)
    @PostMapping
    public ResponseEntity<?> createPost(@RequestBody Post postRequest) {

        String email = SecurityContextHolder
                .getContext()
                .getAuthentication()
                .getName();

        Post post = Post.builder()
                .content(postRequest.getContent())
                .authorEmail(email)
                .build();

        postRepository.save(post);

        return ResponseEntity.ok(post);
    }

    // 🔹 Get All Posts
    @GetMapping
    public ResponseEntity<List<Post>> getAllPosts() {
        return ResponseEntity.ok(
                postRepository.findAll(
                        org.springframework.data.domain.Sort.by("createdAt").descending()
                )
        );
    }
}