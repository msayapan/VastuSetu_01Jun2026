package com.vastusetu.user.dto;

import com.vastusetu.user.entity.UserDeviceEntity.Platform;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record RegisterDeviceRequest(
        @NotBlank @Size(max = 255) String deviceId,
        @NotNull Platform platform,
        @Size(max = 100) String deviceName,
        @Size(max = 50) String osVersion,
        @Size(max = 50) String appVersion,
        @Size(max = 500) String pushToken) {}
