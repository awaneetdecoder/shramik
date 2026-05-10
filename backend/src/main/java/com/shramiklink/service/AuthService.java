package com.shramiklink.service;

import com.shramiklink.dto.AuthResponse;
import com.shramiklink.dto.SendOtpRequest;
import com.shramiklink.dto.VerifyOtpRequest;
import com.shramiklink.entity.User;
import com.shramiklink.repository.UserRepository;
import com.shramiklink.security.JwtUtil;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.util.Optional;

@Service
@RequiredArgsConstructor
@Slf4j
public class AuthService {

    private final OtpService otpService;
    private final UserRepository userRepository;
    private final JwtUtil jwtUtil;

    // Step 1: Send OTP to phone number
    public String sendOtp(SendOtpRequest request) {
        String result = otpService.sendOtp(request.getPhone());
        log.info("OTP requested for phone: {}", request.getPhone());
        return result;
    }

    // Step 2: Verify OTP → return JWT token
    // If it's a new user, create their account first
    public AuthResponse verifyOtpAndLogin(VerifyOtpRequest request) {
        // Validate OTP
        boolean valid = otpService.verifyOtp(request.getPhone(), request.getOtp());
        if (!valid) {
            throw new RuntimeException("Invalid or expired OTP");
        }

        // Check if user already exists
        Optional<User> existingUser = userRepository.findByPhone(request.getPhone());
        boolean isNewUser = existingUser.isEmpty();

        User user;
        if (isNewUser) {
            // First time login → create a basic user account
            // They'll complete their profile in the next screen
            user = new User();
            user.setPhone(request.getPhone());
            user.setName("ShramikLink User"); // Placeholder until profile is set
            user.setRole(request.getRole() != null ? request.getRole() : "WORKER");
            user = userRepository.save(user);
            log.info("New user registered: {}", request.getPhone());
        } else {
            user = existingUser.get();
        }

        // Generate JWT — valid for 7 days
        String token = jwtUtil.generateToken(user.getId(), user.getPhone(), user.getRole());

        return new AuthResponse(token, user.getId(), user.getName(), user.getRole(), isNewUser);
    }
}
