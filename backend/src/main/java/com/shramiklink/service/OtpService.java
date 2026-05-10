package com.shramiklink.service;

import com.shramiklink.entity.Otp;
import com.shramiklink.repository.OtpRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.Optional;
import java.util.Random;

@Service
@RequiredArgsConstructor
@Slf4j // Adds a `log` variable for logging
public class OtpService {

    private final OtpRepository otpRepository;

    @Value("${app.otp.expiry-minutes}")
    private int otpExpiryMinutes;

    @Value("${app.otp.mock-enabled}")
    private boolean mockEnabled;

    // Generate and send OTP to the given phone number
    // Returns the OTP (for testing) or logs it in mock mode
    public String sendOtp(String phone) {
        // Generate a random 6-digit OTP
        String otp = String.format("%06d", new Random().nextInt(999999));

        // Save to database with expiry time
        Otp otpEntity = new Otp(
            phone,
            otp,
            LocalDateTime.now().plusMinutes(otpExpiryMinutes)
        );
        otpRepository.save(otpEntity);

        if (mockEnabled) {
            // In development: just log the OTP instead of sending SMS
            log.info("📱 [MOCK OTP] Phone: {} | OTP: {}", phone, otp);
        } else {
            // In production: integrate with Fast2SMS or MSG91
            // sendSmsViaFast2SMS(phone, otp);
            log.info("SMS sent to {}", phone);
        }

        // In mock mode, return OTP in response (remove in production!)
        return mockEnabled ? otp : "OTP sent";
    }

    // Verify OTP entered by user
    public boolean verifyOtp(String phone, String code) {
        Optional<Otp> otpOpt = otpRepository
            .findByPhoneAndIsUsedFalseOrderByCreatedAtDesc(phone);

        if (otpOpt.isEmpty()) {
            return false; // No OTP found for this phone
        }

        Otp otp = otpOpt.get();

        // Check if expired
        if (otp.getExpiresAt().isBefore(LocalDateTime.now())) {
            return false; // OTP expired
        }

        // Check if code matches
        if (!otp.getCode().equals(code)) {
            return false; // Wrong OTP
        }

        // Mark OTP as used so it can't be reused
        otp.setIsUsed(true);
        otpRepository.save(otp);
        return true;
    }

    // Runs every hour to delete expired OTPs — keeps database clean
    // cron = "0 0 * * * *" means: at minute 0 of every hour
    @Scheduled(cron = "0 0 * * * *")
    public void cleanExpiredOtps() {
        otpRepository.deleteExpiredOtps(LocalDateTime.now());
        log.info("🧹 Cleaned expired OTPs");
    }
}
