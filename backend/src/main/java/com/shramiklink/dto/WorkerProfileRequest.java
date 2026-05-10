package com.shramiklink.dto;

import com.shramiklink.enums.AvailabilityStatus;
import com.shramiklink.enums.SkillType;
import lombok.Data;

import java.math.BigDecimal;

// Worker fills this form when setting up their profile for the first time
@Data
public class WorkerProfileRequest {
    private String name;
    private String aadhaarNumber;    // We'll mask this before storing
    private SkillType skill;
    private String pincode;
    private String city;
    private BigDecimal dailyRate;    // e.g., 850 means ₹850/day
    private String bio;
    private String fcmToken;         // For push notifications
}
