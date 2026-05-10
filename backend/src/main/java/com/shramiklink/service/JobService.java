package com.shramiklink.service;

import com.shramiklink.dto.CreateJobRequest;
import com.shramiklink.dto.JobResponse;
import com.shramiklink.entity.Job;
import com.shramiklink.entity.User;
import com.shramiklink.enums.AvailabilityStatus;
import com.shramiklink.enums.JobStatus;
import com.shramiklink.repository.JobRepository;
import com.shramiklink.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
public class JobService {

    private final JobRepository jobRepository;
    private final UserRepository userRepository;
    private final WorkerService workerService;
    private final SimpMessagingTemplate messagingTemplate;

    // Platform fee percentage (5%)
    private static final BigDecimal PLATFORM_FEE_PERCENT = new BigDecimal("0.05");

    // Employer creates a job booking
    // @Transactional: if anything fails, ALL database changes are rolled back
    @Transactional
    public JobResponse createJob(Long employerId, CreateJobRequest request) {
        User employer = userRepository.findById(employerId)
            .orElseThrow(() -> new RuntimeException("Employer not found"));

        User worker = userRepository.findById(request.getWorkerId())
            .orElseThrow(() -> new RuntimeException("Worker not found"));

        // Calculate payment amounts
        // totalAmount = dailyRate * (hours / 8) — assuming 8-hour workday
        BigDecimal totalAmount = worker.getDailyRate()
            .multiply(BigDecimal.valueOf(request.getEstimatedHours()))
            .divide(BigDecimal.valueOf(8), 2, java.math.RoundingMode.HALF_UP);

        BigDecimal platformFee = totalAmount.multiply(PLATFORM_FEE_PERCENT)
            .setScale(2, java.math.RoundingMode.HALF_UP);

        // Create the job record
        Job job = new Job();
        job.setEmployer(employer);
        job.setWorker(worker);
        job.setSkillRequired(request.getSkillRequired());
        job.setSiteAddress(request.getSiteAddress());
        job.setPincode(request.getPincode());
        job.setDescription(request.getDescription());
        job.setEstimatedHours(request.getEstimatedHours());
        job.setTotalAmount(totalAmount);
        job.setPlatformFee(platformFee);
        job.setStatus(JobStatus.PENDING);
        job.setPaymentStatus("PENDING");

        job = jobRepository.save(job);

        // Notify worker via WebSocket: "You have a new job request!"
        // Worker app is subscribed to "/queue/jobs/{workerId}"
        messagingTemplate.convertAndSendToUser(
            worker.getId().toString(),
            "/queue/jobs",
            JobResponse.from(job)
        );

        log.info("Job {} created: {} → worker {}", job.getId(), employer.getName(), worker.getName());
        return JobResponse.from(job);
    }

    // Worker accepts or rejects a job
    @Transactional
    public JobResponse updateJobStatus(Long jobId, Long userId, JobStatus newStatus) {
        Job job = jobRepository.findById(jobId)
            .orElseThrow(() -> new RuntimeException("Job not found"));

        // Only the assigned worker can accept/reject
        if (!job.getWorker().getId().equals(userId) &&
            !job.getEmployer().getId().equals(userId)) {
            throw new RuntimeException("Unauthorized to update this job");
        }

        job.setStatus(newStatus);

        if (newStatus == JobStatus.ACCEPTED) {
            // Worker accepted → mark them as BUSY so they don't get more requests
            workerService.updateAvailability(userId, AvailabilityStatus.BUSY);
        }

        if (newStatus == JobStatus.COMPLETED) {
            job.setCompletedAt(LocalDateTime.now());
            // Mark payment as held — released after rating
            job.setPaymentStatus("HOLD");
            // Worker is free again after completing
            workerService.updateAvailability(userId, AvailabilityStatus.AVAILABLE_NOW);
        }

        job = jobRepository.save(job);

        // Notify employer about status change
        messagingTemplate.convertAndSendToUser(
            job.getEmployer().getId().toString(),
            "/queue/job-updates",
            JobResponse.from(job)
        );

        return JobResponse.from(job);
    }

    // Employer rates the worker and releases payment
    @Transactional
    public JobResponse rateAndPay(Long jobId, Long employerId, int rating, String feedback) {
        Job job = jobRepository.findById(jobId)
            .orElseThrow(() -> new RuntimeException("Job not found"));

        if (!job.getEmployer().getId().equals(employerId)) {
            throw new RuntimeException("Only the employer can rate this job");
        }

        if (job.getStatus() != JobStatus.COMPLETED) {
            throw new RuntimeException("Can only rate completed jobs");
        }

        // Save rating
        job.setWorkerRating(rating);
        job.setWorkerFeedback(feedback);
        job.setPaymentStatus("RELEASED"); // Payment goes to worker

        job = jobRepository.save(job);

        // Update worker's overall rating
        workerService.updateRating(job.getWorker().getId(), rating);

        log.info("Job {} rated {} stars, payment released", jobId, rating);
        return JobResponse.from(job);
    }

    // Get all jobs for a worker (their job history)
    public List<JobResponse> getWorkerJobs(Long workerId) {
        return jobRepository.findByWorkerIdOrderByCreatedAtDesc(workerId)
            .stream().map(JobResponse::from).collect(Collectors.toList());
    }

    // Get all jobs created by an employer
    public List<JobResponse> getEmployerJobs(Long employerId) {
        return jobRepository.findByEmployerIdOrderByCreatedAtDesc(employerId)
            .stream().map(JobResponse::from).collect(Collectors.toList());
    }

    // Pending jobs in a pincode — shown to workers as "urgent requests"
    public List<JobResponse> getPendingJobsInPincode(String pincode) {
        return jobRepository.findByPincodeAndStatus(pincode, JobStatus.PENDING)
            .stream().map(JobResponse::from).collect(Collectors.toList());
    }
}
