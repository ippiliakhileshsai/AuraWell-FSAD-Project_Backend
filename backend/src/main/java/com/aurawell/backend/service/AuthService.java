package com.aurawell.backend.service;

import com.aurawell.backend.dto.*;
import com.aurawell.backend.entity.*;
import com.aurawell.backend.repository.*;
import com.aurawell.backend.security.JwtUtil;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.authentication.*;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
@Slf4j
public class AuthService {

    private final UserRepository userRepository;
    private final UserSessionRepository sessionRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtUtil jwtUtil;
    private final AuthenticationManager authenticationManager;

    @Transactional
    public AuthResponse register(RegisterRequest request, HttpServletRequest httpRequest) {
        // Check if email is already registered
        if (userRepository.existsByEmail(request.getEmail())) {
            return AuthResponse.failure("An account with this email already exists.");
        }

        // Save user with BCrypt-hashed password
        User user = User.builder()
                .email(request.getEmail())
                .password(passwordEncoder.encode(request.getPassword()))
                .fullName(request.getFullName())
                .role(User.Role.USER)
                .build();
        user = userRepository.save(user);

        // Generate JWT and record session
        String token = jwtUtil.generateToken(user.getEmail());
        recordSession(user, token, httpRequest);

        log.info("New user registered: {}", user.getEmail());
        return AuthResponse.success(token, user.getEmail(),
                user.getFullName(), user.getRole().name());
    }

    @Transactional
    public AuthResponse login(LoginRequest request, HttpServletRequest httpRequest) {
        // Authenticate — throws BadCredentialsException if wrong password
        try {
            authenticationManager.authenticate(
                    new UsernamePasswordAuthenticationToken(
                            request.getEmail(), request.getPassword()));
        } catch (BadCredentialsException e) {
            log.warn("Failed login attempt for: {}", request.getEmail());
            return AuthResponse.failure("Invalid email or password.");
        }

        User user = userRepository.findByEmail(request.getEmail()).orElseThrow();
        String token = jwtUtil.generateToken(user.getEmail());
        recordSession(user, token, httpRequest);

        log.info("User logged in: {}", user.getEmail());
        return AuthResponse.success(token, user.getEmail(),
                user.getFullName(), user.getRole().name());
    }

    @Transactional
    public AuthResponse logout(String email) {
        User user = userRepository.findByEmail(email).orElseThrow();
        sessionRepository.deactivateAllSessionsForUser(user.getId());
        log.info("User logged out: {}", email);
        return AuthResponse.builder()
                .message("Logged out successfully")
                .success(true)
                .build();
    }

    private void recordSession(User user, String token, HttpServletRequest request) {
        // Support for proxied requests (e.g., load balancers)
        String ip = request.getHeader("X-Forwarded-For");
        if (ip == null || ip.isEmpty()) {
            ip = request.getRemoteAddr();
        }

        sessionRepository.save(UserSession.builder()
                .user(user)
                .tokenHash(String.valueOf(token.hashCode()))
                .ipAddress(ip)
                .isActive(true)
                .build());
    }
}
