package com.shramiklink.entity;

import jakarta.persistence.*;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.CreationTimestamp;

import java.time.LocalDateTime;

// Stores OTPs temporarily. We delete them after use or expiry.
// This is safer than storing OTPs in the User table.
@Entity
@Table(name = "otps")
@Data
@NoArgsConstructor
public class Otp {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 15)
    private String phone;

    // 6-digit OTP code (in production, send via SMS gateway)
    @Column(nullable = false, length = 6)
    private String code;

    // OTP expires after 5 minutes (configured in application.properties)
    @Column(name = "expires_at", nullable = false)
    private LocalDateTime expiresAt;

    // Once used, mark it so it can't be reused
    @Column(name = "is_used")
    private Boolean isUsed = false;

    @CreationTimestamp
    @Column(name = "created_at", updatable = false)
    private LocalDateTime createdAt;

    // Constructor for easy OTP creation
    public Otp(String phone, String code, LocalDateTime expiresAt) {
        this.phone = phone;
        this.code = code;
        this.expiresAt = expiresAt;
    }
}
