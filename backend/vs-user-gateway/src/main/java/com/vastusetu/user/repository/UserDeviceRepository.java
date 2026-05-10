package com.vastusetu.user.repository;

import com.vastusetu.user.entity.UserDeviceEntity;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface UserDeviceRepository extends JpaRepository<UserDeviceEntity, UUID> {

    List<UserDeviceEntity> findByUserIdAndActiveTrue(UUID userId);

    Optional<UserDeviceEntity> findByUserIdAndDeviceId(UUID userId, String deviceId);
}
