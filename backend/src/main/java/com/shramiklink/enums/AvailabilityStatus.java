package com.shramiklink.enums;

// Worker's current availability — shown in real-time on the employer app
public enum AvailabilityStatus {
    AVAILABLE_NOW,       // Worker is free right now
    AVAILABLE_TOMORROW,  // Worker is busy today, free tomorrow
    BUSY,                // Worker is on a job
    OFFLINE              // Worker is not accepting jobs
}
