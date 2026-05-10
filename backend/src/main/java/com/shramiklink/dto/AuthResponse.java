package com.shramiklink.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

// Sent back to client after successful OTP verification
// Client stores this JWT and sends it as "Authorization: Bearer <token>" header
@Data
@AllArgsConstructor
@NoArgsConstructor
public class AuthResponse {
    private String token;          // JWT token (valid for 7 days)
    private Long userId;
    private String name;
    private String role;           // "WORKER" or "EMPLOYER"
    private boolean isNewUser;     // If true, client should show profile setup screen
}
