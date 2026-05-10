package com.shramiklink.security;

import io.jsonwebtoken.*;
import io.jsonwebtoken.security.Keys;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import java.security.Key;
import java.util.Date;

// JWT = JSON Web Token. Think of it like a signed hall-pass.
// After OTP login, server gives the user a JWT. User sends it with every request.
// Server verifies the signature — no need to look up sessions in DB each time.
@Component
public class JwtUtil {

    // Loaded from application.properties
    @Value("${app.jwt.secret}")
    private String jwtSecret;

    @Value("${app.jwt.expiration}")
    private long jwtExpiration; // milliseconds

    // Create the signing key from our secret string
    private Key getSigningKey() {
        return Keys.hmacShaKeyFor(jwtSecret.getBytes());
    }

    // Generate a JWT token for a user after successful OTP verification
    // The token contains userId and phone — employer/worker can be fetched from DB
    public String generateToken(Long userId, String phone, String role) {
        return Jwts.builder()
                .setSubject(phone)               // "who" the token is for
                .claim("userId", userId)          // embed userId in the token
                .claim("role", role)              // embed role (WORKER/EMPLOYER)
                .setIssuedAt(new Date())          // when it was created
                .setExpiration(new Date(System.currentTimeMillis() + jwtExpiration))
                .signWith(getSigningKey(), SignatureAlgorithm.HS256) // sign it
                .compact();
    }

    // Extract phone number from a JWT token
    public String getPhoneFromToken(String token) {
        return parseClaims(token).getSubject();
    }

    // Extract userId from token (avoids a DB lookup on every request)
    public Long getUserIdFromToken(String token) {
        return parseClaims(token).get("userId", Long.class);
    }

    // Extract role from token
    public String getRoleFromToken(String token) {
        return parseClaims(token).get("role", String.class);
    }

    // Check if the token is still valid (not expired, not tampered)
    public boolean validateToken(String token) {
        try {
            parseClaims(token); // throws if invalid
            return true;
        } catch (JwtException | IllegalArgumentException e) {
            return false; // expired, tampered, or malformed
        }
    }

    // Internal helper: parse and verify the token signature
    private Claims parseClaims(String token) {
        return Jwts.parserBuilder()
                .setSigningKey(getSigningKey())
                .build()
                .parseClaimsJws(token)
                .getBody();
    }
}
