package com.shramiklink.repository;

import com.shramiklink.entity.Otp;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.Optional;

@Repository
public interface OtpRepository extends JpaRepository<Otp, Long> {

    // Find the latest unused OTP for a phone number
    Optional<Otp> findByPhoneAndIsUsedFalseOrderByCreatedAtDesc(String phone);

    // Cleanup job: delete all expired OTPs (runs every hour via @Scheduled)
    // @Modifying + @Transactional needed for DELETE/UPDATE queries
    @Modifying
    @Transactional
    @Query("DELETE FROM Otp o WHERE o.expiresAt < :now")
    void deleteExpiredOtps(LocalDateTime now);
}
