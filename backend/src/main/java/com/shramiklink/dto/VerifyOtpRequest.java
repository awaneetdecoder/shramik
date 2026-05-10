package com.shramiklink.dto;

import com.shramiklink.enums.AvailabilityStatus;
import com.shramiklink.enums.SkillType;
import jakarta.validation.constraints.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

// Verify OTP and get back a JWT token
@Data
public class VerifyOtpRequest {
    @NotBlank
    private String phone;
    @NotBlank
    @Size(min = 6, max = 6, message = "OTP must be 6 digits")
    private String otp;
    // Optional: role only needed on first login (registration)
    private String role; // "WORKER" or "EMPLOYER"
}
