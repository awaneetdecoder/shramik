package com.shramiklink.websocket;

import com.shramiklink.enums.AvailabilityStatus;
import com.shramiklink.enums.SkillType;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

// This object is sent over WebSocket when a worker changes their availability.
// Employer's Flutter app receives this and updates the UI without refreshing.
@Data
@AllArgsConstructor
@NoArgsConstructor
public class AvailabilityUpdateMessage {
    private Long workerId;
    private String workerName;
    private AvailabilityStatus status;
    private SkillType skill;
}
