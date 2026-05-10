package com.shramiklink.controller;

import com.shramiklink.dto.AuthResponse;
import com.shramiklink.dto.SendOtpRequest;
import com.shramiklink.dto.VerifyOtpRequest;
import com.shramiklink.service.AuthService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

// @RestController: Returns JSON responses automatically
// @RequestMapping: All routes in this class start with "/api/auth"
@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
public class AuthController {

    private final AuthService authService;

    // POST /api/auth/send-otp
    // Body: { "phone": "9876543210" }
    // Response: { "message": "OTP sent", "otp": "123456" (mock only) }
    @PostMapping("/send-otp")
    public ResponseEntity<Map<String, String>> sendOtp(
            @Valid @RequestBody SendOtpRequest request) {
        String result = authService.sendOtp(request);
        return ResponseEntity.ok(Map.of("message", "OTP sent", "mockOtp", result));
    }

    // POST /api/auth/verify-otp
    // Body: { "phone": "9876543210", "otp": "123456", "role": "WORKER" }
    // Response: { "token": "eyJ...", "userId": 1, "role": "WORKER", "isNewUser": true }
    @PostMapping("/verify-otp")
    public ResponseEntity<AuthResponse> verifyOtp(
            @Valid @RequestBody VerifyOtpRequest request) {
        AuthResponse response = authService.verifyOtpAndLogin(request);
        return ResponseEntity.ok(response);
    }

    // GET /api/health — used by Docker/load balancer to check if server is running
    @GetMapping("/health")
    public ResponseEntity<Map<String, String>> health() {
        return ResponseEntity.ok(Map.of("status", "UP", "service", "ShramikLink"));
    }
}
