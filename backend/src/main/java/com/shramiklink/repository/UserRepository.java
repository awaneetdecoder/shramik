package com.shramiklink.repository;

import com.shramiklink.entity.User;
import com.shramiklink.enums.AvailabilityStatus;
import com.shramiklink.enums.SkillType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

// JpaRepository gives us save(), findById(), findAll(), delete() etc. for FREE
// We only write custom queries that JPA can't auto-generate
@Repository
public interface UserRepository extends JpaRepository<User, Long> {

    // Find user by phone number (used in login/OTP verification)
    Optional<User> findByPhone(String phone);

    // Check if a phone is already registered
    boolean existsByPhone(String phone);

    // Core search query: find available workers by skill + pincode
    // Used by employers to find workers near them
    List<User> findBySkillAndPincodeAndAvailabilityStatusAndRole(
            SkillType skill,
            String pincode,
            AvailabilityStatus status,
            String role
    );

    // Search workers in a city when pincode search returns no results
    List<User> findBySkillAndCityAndAvailabilityStatusAndRole(
            SkillType skill,
            String city,
            AvailabilityStatus status,
            String role
    );

    // Get top-rated workers for a skill in a pincode (for homepage recommendations)
    @Query("SELECT u FROM User u WHERE u.skill = :skill AND u.pincode = :pincode " +
           "AND u.role = 'WORKER' ORDER BY u.avgRating DESC, u.totalJobs DESC")
    List<User> findTopWorkersBySkillAndPincode(
            @Param("skill") SkillType skill,
            @Param("pincode") String pincode
    );
}
