package com.shramiklink.dto;

import com.shramiklink.enums.JobStatus;
import com.shramiklink.enums.SkillType;
import com.shramiklink.entity.Job;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

// Employer sends this when booking a worker
@Data
public class CreateJobRequest {
    private Long workerId;          // Which worker to book
    private SkillType skillRequired;
    private String siteAddress;     // Where the work needs to happen
    private String pincode;
    private String description;     // Describe the problem
    private Integer estimatedHours; // How many hours of work
}
