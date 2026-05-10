package com.shramiklink.entity;

import com.shramiklink.enums.JobStatus;
import com.shramiklink.enums.SkillType;
import jakarta.persistence.*;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "jobs")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class Job {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    // Who created this job request (employer)
    // @ManyToOne: Many jobs can be created by one employer
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "employer_id", nullable = false)
    private User employer;

    // Which worker was booked (null until employer picks someone)
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "worker_id")
    private User worker;

    // What type of work is needed
    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private SkillType skillRequired;

    // Where the work needs to happen
    @Column(nullable = false, length = 500)
    private String siteAddress;

    // Pincode helps us find nearby workers via Redis cache
    @Column(nullable = false, length = 10)
    private String pincode;

    // Optional description of the problem (e.g., "pipe leaking in kitchen")
    @Column(length = 1000)
    private String description;

    // Current state of the booking
    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private JobStatus status = JobStatus.PENDING;

    // How many hours of work estimated
    @Column(name = "estimated_hours")
    private Integer estimatedHours;

    // Total amount to pay the worker (hours * daily_rate)
    @Column(name = "total_amount")
    private BigDecimal totalAmount;

    // Platform fee (5% of total_amount) — our revenue
    @Column(name = "platform_fee")
    private BigDecimal platformFee;

    // UPI transaction ID after payment
    @Column(name = "payment_transaction_id")
    private String paymentTransactionId;

    // Payment status: PENDING, HOLD, RELEASED, FAILED
    @Column(name = "payment_status")
    private String paymentStatus = "PENDING";

    // Worker's rating for this job (1-5)
    @Column(name = "worker_rating")
    private Integer workerRating;

    // Employer's feedback text
    @Column(name = "worker_feedback", length = 500)
    private String workerFeedback;

    @CreationTimestamp
    @Column(name = "created_at", updatable = false)
    private LocalDateTime createdAt;

    @UpdateTimestamp
    @Column(name = "updated_at")
    private LocalDateTime updatedAt;

    // When the job was completed
    @Column(name = "completed_at")
    private LocalDateTime completedAt;
}
