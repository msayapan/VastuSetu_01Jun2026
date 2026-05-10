package com.vastusetu.user.repository;

import com.vastusetu.user.entity.UserSubscriptionEntity;
import com.vastusetu.user.entity.UserSubscriptionEntity.SubscriptionStatus;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface UserSubscriptionRepository extends JpaRepository<UserSubscriptionEntity, UUID> {

    List<UserSubscriptionEntity> findByUserId(UUID userId);

    Optional<UserSubscriptionEntity> findFirstByUserIdAndStatus(UUID userId, SubscriptionStatus status);
}
