package com.vastusetu.user.service;

import com.vastusetu.common.exception.BusinessException;
import com.vastusetu.user.dto.RegisterDeviceRequest;
import com.vastusetu.user.entity.UserDeviceEntity;
import com.vastusetu.user.repository.UserDeviceRepository;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class UserDeviceService {

    private final UserDeviceRepository deviceRepository;
    private final UserService userService;

    @Transactional(readOnly = true)
    public List<UserDeviceEntity> listActive(UUID userId) {
        userService.getByIdOrThrow(userId);
        return deviceRepository.findByUserIdAndActiveTrue(userId);
    }

    @Transactional
    public UserDeviceEntity register(UUID userId, RegisterDeviceRequest req) {
        userService.getByIdOrThrow(userId);

        UserDeviceEntity device =
                deviceRepository
                        .findByUserIdAndDeviceId(userId, req.deviceId())
                        .orElseGet(
                                () ->
                                        UserDeviceEntity.builder()
                                                .userId(userId)
                                                .deviceId(req.deviceId())
                                                .platform(req.platform())
                                                .trusted(false)
                                                .active(true)
                                                .build());

        device.setDeviceName(req.deviceName());
        device.setOsVersion(req.osVersion());
        device.setAppVersion(req.appVersion());
        device.setPushToken(req.pushToken());
        device.setLastActiveAt(Instant.now());
        device.setActive(true);

        return deviceRepository.save(device);
    }

    @Transactional
    public void deregister(UUID userId, UUID deviceRecordId) {
        UserDeviceEntity device =
                deviceRepository
                        .findById(deviceRecordId)
                        .filter(d -> d.getUserId().equals(userId))
                        .orElseThrow(() -> BusinessException.notFound("UserDevice", deviceRecordId));
        device.setActive(false);
    }
}
