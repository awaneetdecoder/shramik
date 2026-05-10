package com.shramiklink.controller;

import com.shramiklink.dto.CreateJobRequest;
import com.shramiklink.dto.JobResponse;
import com.shramiklink.enums.JobStatus;
import com.shramiklink.security.JwtUtil;
import com.shramiklink.service.JobService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/jobs")
@RequiredArgsConstructor
public class JobController {

    private final JobService jobService;
    private final JwtUtil jwtUtil;

    private Long getUserIdFromToken(String authHeader) {
        return jwtUtil.getUserIdFromToken(authHeader.substring(7));
    }

    // POST /api/jobs
    // Employer creates a job booking
    @PostMapping
    public ResponseEntity<JobResponse> createJob(
            @RequestHeader("Authorization") String authHeader,
            @RequestBody CreateJobRequest request) {
        Long employerId = getUserIdFromToken(authHeader);
        return ResponseEntity.ok(jobService.createJob(employerId, request));
    }

    // PATCH /api/jobs/{id}/status
    // Worker accepts/rejects/completes a job
    // Body: { "status": "ACCEPTED" }
    @PatchMapping("/{id}/status")
    public ResponseEntity<JobResponse> updateStatus(
            @RequestHeader("Authorization") String authHeader,
            @PathVariable Long id,
            @RequestParam String status) {
        Long userId = getUserIdFromToken(authHeader);
        return ResponseEntity.ok(
            jobService.updateJobStatus(id, userId, JobStatus.valueOf(status))
        );
    }

    // POST /api/jobs/{id}/rate
    // Employer rates the worker after job is done
    // Body: { "rating": 5, "feedback": "Excellent work!" }
    @PostMapping("/{id}/rate")
    public ResponseEntity<JobResponse> rateJob(
            @RequestHeader("Authorization") String authHeader,
            @PathVariable Long id,
            @RequestBody Map<String, Object> body) {
        Long employerId = getUserIdFromToken(authHeader);
        int rating = (int) body.get("rating");
        String feedback = (String) body.getOrDefault("feedback", "");
        return ResponseEntity.ok(jobService.rateAndPay(id, employerId, rating, feedback));
    }

    // GET /api/jobs/worker — Worker's job history
    @GetMapping("/worker")
    public ResponseEntity<List<JobResponse>> getWorkerJobs(
            @RequestHeader("Authorization") String authHeader) {
        Long workerId = getUserIdFromToken(authHeader);
        return ResponseEntity.ok(jobService.getWorkerJobs(workerId));
    }

    // GET /api/jobs/employer — Employer's created jobs
    @GetMapping("/employer")
    public ResponseEntity<List<JobResponse>> getEmployerJobs(
            @RequestHeader("Authorization") String authHeader) {
        Long employerId = getUserIdFromToken(authHeader);
        return ResponseEntity.ok(jobService.getEmployerJobs(employerId));
    }

    // GET /api/jobs/nearby?pincode=201001 — Pending jobs near a worker
    @GetMapping("/nearby")
    public ResponseEntity<List<JobResponse>> getNearbyJobs(@RequestParam String pincode) {
        return ResponseEntity.ok(jobService.getPendingJobsInPincode(pincode));
    }
}
