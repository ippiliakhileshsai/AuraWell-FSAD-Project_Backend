package com.aurawell.backend.entity;

import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "user_sessions")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class UserSession {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @Column(name = "token_hash", length = 500)
    private String tokenHash;

    @Column(name = "logged_in_at")
    @Builder.Default
    private LocalDateTime loggedInAt = LocalDateTime.now();

    @Column(name = "logged_out_at")
    private LocalDateTime loggedOutAt;

    @Column(name = "ip_address")
    private String ipAddress;

    @Column(name = "is_active")
    @Builder.Default
    private Boolean isActive = true;
}
