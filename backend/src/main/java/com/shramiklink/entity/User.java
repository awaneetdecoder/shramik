package com.shramiklink.entity;

import com.shramiklink.enums.AvailabilityStatus;
import com.shramiklink.enums.SkillType;
import jakarta.persistence.*;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

// @Entity: This class maps to a database table called "users"
// @Data (Lombok): Auto-generates getters, setters, equals, hashCode, toString
@Entity
@Table(name = "users")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class User {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY) // Auto-increment ID
    private Long id;

    // Phone is the primary identifier — we use OTP login, no passwords
    @Column(unique = true, nullable = false, length = 15)
    private String phone;

    @Column(nullable = false)
    private String name;

    // "WORKER" or "EMPLOYER" — determines which app screens they see
    @Column(nullable = false)
    private String role; // "WORKER" or "EMPLOYER"

    // Worker-only fields below (null for employers)

    // Aadhaar masked for privacy: stored as "XXXX-XXXX-1234"
    @Column(length = 20)
    private String aadhaarMasked;

    // True after admin manually verifies Aadhaar (reduces fraud)
    @Column(name = "is_verified")
    private Boolean isVerified = false;

    // Worker's skill (plumber, electrician, etc.)
    @Enumerated(EnumType.STRING)
    private SkillType skill;

    // 6-digit pincode where the worker operates
    @Column(length = 10)
    private String pincode;

    // City name for display (e.g., "Ghaziabad")
    private String city;

    // Worker's daily rate in rupees (₹500–₹2000 typical range)
    @Column(name = "daily_rate")
    private BigDecimal dailyRate;

    // Current availability — cached in Redis for fast lookup
    @Enumerated(EnumType.STRING)
    @Column(name = "availability_status")
    private AvailabilityStatus availabilityStatus = AvailabilityStatus.OFFLINE;

    // Average rating out of 5 (recalculated after each job)
    @Column(name = "avg_rating")
    private Double avgRating = 0.0;

    // Total jobs completed (builds trust for employers)
    @Column(name = "total_jobs")
    private Integer totalJobs = 0;

    // Profile photo URL (stored in cloud storage like Cloudinary)
    @Column(name = "profile_photo_url")
    private String profilePhotoUrl;

    // Worker's bio / self description
    @Column(length = 500)
    private String bio;

    // FCM token for push notifications when a job request comes in
    @Column(name = "fcm_token")
    private String fcmToken;

    // Auto-filled by Hibernate when record is created/updated
    @CreationTimestamp
    @Column(name = "created_at", updatable = false)
    private LocalDateTime createdAt;

    @UpdateTimestamp
    @Column(name = "updated_at")
    private LocalDateTime updatedAt;
}
