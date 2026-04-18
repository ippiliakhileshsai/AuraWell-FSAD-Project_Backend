package com.aurawell.backend.dto;

import lombok.*;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class AuthResponse {

    private String token;
    private String email;
    private String fullName;
    private String role;
    private String message;
    private boolean success;

    public static AuthResponse success(String token, String email,
                                       String fullName, String role) {
        return AuthResponse.builder()
                .token(token)
                .email(email)
                .fullName(fullName)
                .role(role)
                .message("Authentication successful")
                .success(true)
                .build();
    }

    public static AuthResponse failure(String message) {
        return AuthResponse.builder()
                .message(message)
                .success(false)
                .build();
    }
}
