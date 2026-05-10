package com.shramiklink.controller;

import com.shramiklink.dto.WorkerProfileRequest;
import com.shramiklink.dto.WorkerResponse;
import com.shramiklink.enums.AvailabilityStatus;
import com.shramiklink.repository.UserRepository;
import com.shramiklink.security.JwtUtil;
import com.shramiklink.service.WorkerService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/workers")
@RequiredArgsConstructor
public class WorkerController {

    private final WorkerService workerService;
    private final JwtUtil jwtUtil;

    // Helper: extracts userId from the JWT in the Authorization header
    private Long getUserIdFromToken(String authHeader) {
        String token = authHeader.substring(7); // Remove "Bearer "
        return jwtUtil.getUserIdFromToken(token);
    }

    // PUT /api/workers/profile
    // Worker sets up their profile (name, skill, Aadhaar, etc.)
    @PutMapping("/profile")
    public ResponseEntity<WorkerResponse> updateProfile(
            @RequestHeader("Authorization") String authHeader,
            @RequestBody WorkerProfileRequest request) {
        Long userId = getUserIdFromToken(authHeader);
        WorkerResponse response = workerService.updateProfile(userId, request);
        return ResponseEntity.ok(response);
    }

    // GET /api/workers/{id}
    // Employer views a worker's profile before booking
    @GetMapping("/{id}")
    public ResponseEntity<WorkerResponse> getProfile(@PathVariable Long id) {
        return ResponseEntity.ok(workerService.getWorkerProfile(id));
    }

    // PATCH /api/workers/availability
    // Worker sets: AVAILABLE_NOW / AVAILABLE_TOMORROW / OFFLINE
    // Body: { "status": "AVAILABLE_NOW" }
    @PatchMapping("/availability")
    public ResponseEntity<Void> updateAvailability(
            @RequestHeader("Authorization") String authHeader,
            @RequestParam String status) {
        Long userId = getUserIdFromToken(authHeader);
        workerService.updateAvailability(userId, AvailabilityStatus.valueOf(status));
        return ResponseEntity.ok().build();
    }

    // GET /api/workers/search?skill=PLUMBER&pincode=201001
    // Employer searches for available workers
    @GetMapping("/search")
    public ResponseEntity<List<WorkerResponse>> searchWorkers(
            @RequestParam String skill,
            @RequestParam String pincode) {
        return ResponseEntity.ok(workerService.searchWorkers(skill, pincode));
    }
}
