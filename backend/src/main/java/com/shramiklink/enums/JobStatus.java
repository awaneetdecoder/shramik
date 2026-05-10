package com.shramiklink.enums;

// Lifecycle of a job booking
public enum JobStatus {
    PENDING,       // Employer created booking, waiting for worker to accept
    ACCEPTED,      // Worker accepted the job
    IN_PROGRESS,   // Worker started the job (checked in on-site)
    COMPLETED,     // Job done, payment released from hold
    CANCELLED,     // Employer or worker cancelled
    DISPUTED       // Payment disputed, admin review needed
}
