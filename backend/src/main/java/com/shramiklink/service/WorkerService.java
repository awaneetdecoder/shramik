package com.shramiklink.service;

import com.shramiklink.dto.WorkerProfileRequest;
import com.shramiklink.dto.WorkerResponse;
import com.shramiklink.entity.User;
import com.shramiklink.enums.AvailabilityStatus;
import com.shramiklink.repository.UserRepository;
import com.shramiklink.websocket.AvailabilityUpdateMessage;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
public class WorkerService {

    private final UserRepository userRepository;
    private final SimpMessagingTemplate messagingTemplate; // for WebSocket push

    // Save or update worker's profile details
    public WorkerResponse updateProfile(Long userId, WorkerProfileRequest request) {
        User user = userRepository.findById(userId)
            .orElseThrow(() -> new RuntimeException("User not found"));

        // Mask Aadhaar — only store last 4 digits for display
        // E.g., "123456789012" → "XXXX-XXXX-9012"
        if (request.getAadhaarNumber() != null && request.getAadhaarNumber().length() == 12) {
            String masked = "XXXX-XXXX-" + request.getAadhaarNumber().substring(8);
            user.setAadhaarMasked(masked);
        }

        user.setName(request.getName());
        user.setSkill(request.getSkill());
        user.setPincode(request.getPincode());
        user.setCity(request.getCity());
        user.setDailyRate(request.getDailyRate());
        user.setBio(request.getBio());
        if (request.getFcmToken() != null) {
            user.setFcmToken(request.getFcmToken());
        }

        user = userRepository.save(user);
        return WorkerResponse.from(user);
    }

    // Worker toggles their availability from the dashboard
    // @CacheEvict: removes old cached results for this pincode so fresh data loads
    @CacheEvict(value = "workers", key = "#pincode + ':' + #skill")
    public void updateAvailability(Long userId, AvailabilityStatus status) {
        User worker = userRepository.findById(userId)
            .orElseThrow(() -> new RuntimeException("Worker not found"));

        worker.setAvailabilityStatus(status);
        userRepository.save(worker);

        // Push real-time update to employers viewing this pincode
        // Employers subscribed to "/topic/availability/201001" get instant update
        String topic = "/topic/availability/" + worker.getPincode();
        messagingTemplate.convertAndSend(topic, new AvailabilityUpdateMessage(
            worker.getId(),
            worker.getName(),
            status,
            worker.getSkill()
        ));

        log.info("Worker {} updated availability to: {}", userId, status);
    }

    // Search available workers by skill + pincode
    // @Cacheable: if result is already in Redis, skip DB query
    // Cache key example: "workers:201001:PLUMBER"
    @Cacheable(value = "workers", key = "#pincode + ':' + #skill")
    public List<WorkerResponse> searchWorkers(String skill, String pincode) {
        com.shramiklink.enums.SkillType skillType =
            com.shramiklink.enums.SkillType.valueOf(skill.toUpperCase());

        List<User> workers = userRepository.findBySkillAndPincodeAndAvailabilityStatusAndRole(
            skillType,
            pincode,
            AvailabilityStatus.AVAILABLE_NOW,
            "WORKER"
        );

        return workers.stream()
            .map(WorkerResponse::from)
            .collect(Collectors.toList());
    }

    // Get a single worker's full profile (for employer's "Worker Detail" screen)
    public WorkerResponse getWorkerProfile(Long workerId) {
        User worker = userRepository.findById(workerId)
            .orElseThrow(() -> new RuntimeException("Worker not found"));
        return WorkerResponse.from(worker);
    }

    // Recalculate and update worker's average rating after a job is rated
    public void updateRating(Long workerId, int newRating) {
        User worker = userRepository.findById(workerId)
            .orElseThrow(() -> new RuntimeException("Worker not found"));

        // Rolling average formula: newAvg = (oldAvg * totalJobs + newRating) / (totalJobs + 1)
        double currentAvg = worker.getAvgRating() != null ? worker.getAvgRating() : 0.0;
        int totalJobs = worker.getTotalJobs() != null ? worker.getTotalJobs() : 0;

        double newAvg = ((currentAvg * totalJobs) + newRating) / (totalJobs + 1);
        worker.setAvgRating(Math.round(newAvg * 10.0) / 10.0); // round to 1 decimal
        worker.setTotalJobs(totalJobs + 1);

        userRepository.save(worker);
    }
}
