package com.shramiklink.dto;

import com.shramiklink.entity.Job;
import com.shramiklink.enums.JobStatus;
import com.shramiklink.enums.SkillType;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

// Full job details returned to both workers and employers
@Data
public class JobResponse {
    private Long id;
    private Long employerId;
    private String employerName;
    private Long workerId;
    private String workerName;
    private SkillType skillRequired;
    private String siteAddress;
    private String pincode;
    private String description;
    private JobStatus status;
    private Integer estimatedHours;
    private BigDecimal totalAmount;
    private BigDecimal platformFee;
    private String paymentStatus;
    private Integer workerRating;
    private String workerFeedback;
    private LocalDateTime createdAt;
    private LocalDateTime completedAt;

    public static JobResponse from(Job job) {
        JobResponse dto = new JobResponse();
        dto.setId(job.getId());
        dto.setEmployerId(job.getEmployer().getId());
        dto.setEmployerName(job.getEmployer().getName());
        if (job.getWorker() != null) {
            dto.setWorkerId(job.getWorker().getId());
            dto.setWorkerName(job.getWorker().getName());
        }
        dto.setSkillRequired(job.getSkillRequired());
        dto.setSiteAddress(job.getSiteAddress());
        dto.setPincode(job.getPincode());
        dto.setDescription(job.getDescription());
        dto.setStatus(job.getStatus());
        dto.setEstimatedHours(job.getEstimatedHours());
        dto.setTotalAmount(job.getTotalAmount());
        dto.setPlatformFee(job.getPlatformFee());
        dto.setPaymentStatus(job.getPaymentStatus());
        dto.setWorkerRating(job.getWorkerRating());
        dto.setWorkerFeedback(job.getWorkerFeedback());
        dto.setCreatedAt(job.getCreatedAt());
        dto.setCompletedAt(job.getCompletedAt());
        return dto;
    }
}
