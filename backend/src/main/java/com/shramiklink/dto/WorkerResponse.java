package com.shramiklink.dto;

import com.shramiklink.enums.AvailabilityStatus;
import com.shramiklink.enums.SkillType;
import com.shramiklink.entity.User;
import lombok.Data;

import java.math.BigDecimal;

// Clean view of a worker shown to employers in search results
// No sensitive data (Aadhaar, phone) exposed here
@Data
public class WorkerResponse {
    private Long id;
    private String name;
    private SkillType skill;
    private String pincode;
    private String city;
    private BigDecimal dailyRate;
    private AvailabilityStatus availabilityStatus;
    private Double avgRating;
    private Integer totalJobs;
    private String profilePhotoUrl;
    private String bio;
    private boolean isVerified;

    // Static factory method: converts a User entity to this DTO
    // Keeps conversion logic here instead of spreading it across services
    public static WorkerResponse from(User user) {
        WorkerResponse dto = new WorkerResponse();
        dto.setId(user.getId());
        dto.setName(user.getName());
        dto.setSkill(user.getSkill());
        dto.setPincode(user.getPincode());
        dto.setCity(user.getCity());
        dto.setDailyRate(user.getDailyRate());
        dto.setAvailabilityStatus(user.getAvailabilityStatus());
        dto.setAvgRating(user.getAvgRating());
        dto.setTotalJobs(user.getTotalJobs());
        dto.setProfilePhotoUrl(user.getProfilePhotoUrl());
        dto.setBio(user.getBio());
        dto.setVerified(Boolean.TRUE.equals(user.getIsVerified()));
        return dto;
    }
}
