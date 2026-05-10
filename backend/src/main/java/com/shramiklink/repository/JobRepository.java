package com.shramiklink.repository;

import com.shramiklink.entity.Job;
import com.shramiklink.enums.JobStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface JobRepository extends JpaRepository<Job, Long> {

    // Worker's job history — shows all their past/current jobs
    List<Job> findByWorkerIdOrderByCreatedAtDesc(Long workerId);

    // Employer's posted jobs — shows all jobs an employer created
    List<Job> findByEmployerIdOrderByCreatedAtDesc(Long employerId);

    // Active job for a worker — a worker should only have 1 active job at a time
    List<Job> findByWorkerIdAndStatus(Long workerId, JobStatus status);

    // Pending jobs in a pincode — shown to workers as "urgent requests"
    List<Job> findByPincodeAndStatus(String pincode, JobStatus status);
}
