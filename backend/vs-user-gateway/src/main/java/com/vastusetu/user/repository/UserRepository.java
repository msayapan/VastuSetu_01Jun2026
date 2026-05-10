package com.vastusetu.user.repository;

import com.vastusetu.user.entity.UserEntity;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

@Repository
public interface UserRepository extends JpaRepository<UserEntity, UUID> {

    Optional<UserEntity> findByEmailAddress(String emailAddress);

    Optional<UserEntity> findByPhoneNumber(String phoneNumber);

    Optional<UserEntity> findByReferralCode(String referralCode);

    boolean existsByEmailAddress(String emailAddress);

    boolean existsByPhoneNumber(String phoneNumber);

    @Query(
            "SELECT u FROM UserEntity u "
                    + "WHERE u.deletedAt IS NULL "
                    + "AND (LOWER(u.fullName) LIKE LOWER(CONCAT('%', :query, '%')) "
                    + "  OR LOWER(u.emailAddress) LIKE LOWER(CONCAT('%', :query, '%')))")
    java.util.List<UserEntity> searchActiveUsers(String query, org.springframework.data.domain.Pageable pageable);
}
