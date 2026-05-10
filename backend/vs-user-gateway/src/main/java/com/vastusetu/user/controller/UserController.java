package com.vastusetu.user.controller;

import com.vastusetu.common.dto.ApiResponse;
import com.vastusetu.common.exception.NotImplementedException;
import com.vastusetu.user.dto.RegisterDeviceRequest;
import com.vastusetu.user.dto.RegisterUserRequest;
import com.vastusetu.user.dto.UpdateProfileRequest;
import com.vastusetu.user.dto.UserResponse;
import com.vastusetu.user.entity.UserDeviceEntity;
import com.vastusetu.user.entity.UserEntity;
import com.vastusetu.user.entity.UserProfileEntity;
import com.vastusetu.user.service.UserDeviceService;
import com.vastusetu.user.service.UserProfileService;
import com.vastusetu.user.service.UserService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import java.util.List;
import java.util.UUID;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/users")
@RequiredArgsConstructor
@Tag(name = "Users", description = "User identity, profile, subscriptions, and device management")
public class UserController {

    private final UserService userService;
    private final UserProfileService profileService;
    private final UserDeviceService deviceService;

    @Operation(summary = "Register a new user account")
    @PostMapping("/register")
    public ResponseEntity<ApiResponse<UserResponse>> register(
            @Valid @RequestBody RegisterUserRequest body, HttpServletRequest req) {
        UserEntity user = userService.register(body);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok(UserResponse.from(user), req.getHeader("X-Request-Id")));
    }

    @Operation(summary = "Get user profile by id")
    @SecurityRequirement(name = "bearerAuth")
    @GetMapping("/{userId}")
    @PreAuthorize("#userId == authentication.name or hasRole('ADMIN')")
    public ApiResponse<UserResponse> get(@PathVariable UUID userId, HttpServletRequest req) {
        return ApiResponse.ok(
                UserResponse.from(userService.getByIdOrThrow(userId)), req.getHeader("X-Request-Id"));
    }

    @Operation(summary = "Update user profile")
    @SecurityRequirement(name = "bearerAuth")
    @PutMapping("/{userId}")
    @PreAuthorize("#userId == authentication.name")
    public ApiResponse<UserProfileEntity> updateProfile(
            @PathVariable UUID userId,
            @Valid @RequestBody UpdateProfileRequest body,
            HttpServletRequest req) {
        return ApiResponse.ok(profileService.upsert(userId, body), req.getHeader("X-Request-Id"));
    }

    @Operation(summary = "Soft-delete user account (DPDP right-to-be-forgotten)")
    @SecurityRequirement(name = "bearerAuth")
    @DeleteMapping("/{userId}")
    @PreAuthorize("#userId == authentication.name or hasRole('ADMIN')")
    public ResponseEntity<Void> delete(@PathVariable UUID userId) {
        userService.softDelete(userId);
        return ResponseEntity.noContent().build();
    }

    @Operation(summary = "Search users by name or email (admin only)")
    @SecurityRequirement(name = "bearerAuth")
    @GetMapping("/search")
    @PreAuthorize("hasRole('ADMIN')")
    public ApiResponse<List<UserResponse>> search(
            @RequestParam String q,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            HttpServletRequest req) {
        List<UserResponse> results =
                userService.search(q, page, size).stream().map(UserResponse::from).toList();
        return ApiResponse.ok(results, req.getHeader("X-Request-Id"));
    }

    @Operation(summary = "List active devices for a user")
    @SecurityRequirement(name = "bearerAuth")
    @GetMapping("/{userId}/devices")
    @PreAuthorize("#userId == authentication.name")
    public ApiResponse<List<UserDeviceEntity>> listDevices(
            @PathVariable UUID userId, HttpServletRequest req) {
        return ApiResponse.ok(deviceService.listActive(userId), req.getHeader("X-Request-Id"));
    }

    @Operation(summary = "Register a new device (or update an existing one)")
    @SecurityRequirement(name = "bearerAuth")
    @PostMapping("/{userId}/devices")
    @PreAuthorize("#userId == authentication.name")
    public ResponseEntity<ApiResponse<UserDeviceEntity>> registerDevice(
            @PathVariable UUID userId,
            @Valid @RequestBody RegisterDeviceRequest body,
            HttpServletRequest req) {
        UserDeviceEntity device = deviceService.register(userId, body);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok(device, req.getHeader("X-Request-Id")));
    }

    @Operation(summary = "Deregister a device")
    @SecurityRequirement(name = "bearerAuth")
    @DeleteMapping("/{userId}/devices/{deviceId}")
    @PreAuthorize("#userId == authentication.name")
    public ResponseEntity<Void> deregisterDevice(
            @PathVariable UUID userId, @PathVariable UUID deviceId) {
        deviceService.deregister(userId, deviceId);
        return ResponseEntity.noContent().build();
    }

    @Operation(summary = "Upload KYC documents — Phase 3 stub")
    @SecurityRequirement(name = "bearerAuth")
    @PostMapping("/{userId}/kyc")
    @PreAuthorize("#userId == authentication.name")
    public ApiResponse<Void> uploadKyc(@PathVariable UUID userId) {
        // KYC integration with APISetu requires live credentials — wired in Phase 3.5
        throw new NotImplementedException("uploadKyc");
    }

    @Operation(summary = "Get active subscriptions — Phase 3 stub")
    @SecurityRequirement(name = "bearerAuth")
    @GetMapping("/{userId}/subscriptions")
    @PreAuthorize("#userId == authentication.name or hasRole('ADMIN')")
    public ApiResponse<Void> getSubscriptions(@PathVariable UUID userId) {
        throw new NotImplementedException("getSubscriptions");
    }
}
