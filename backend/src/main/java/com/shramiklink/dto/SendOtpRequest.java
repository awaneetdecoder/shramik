package com.shramiklink.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import lombok.Data;

// DTO = Data Transfer Object
// These classes define the exact JSON structure for API requests/responses.
// We NEVER expose the Entity directly — DTOs prevent leaking sensitive fields.

// --- Request DTOs (what client sends to server) ---

@Data
public class SendOtpRequest {
    @NotBlank(message = "Phone number is required")
    @Pattern(regexp = "^[6-9]\\d{9}$", message = "Enter a valid 10-digit Indian mobile number")
    private String phone;
}
