package com.vastusetu.user.dto;

import com.vastusetu.user.entity.UserEntity.UserType;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

public record RegisterUserRequest(
        @NotBlank @Email @Size(max = 255) String email,
        @NotBlank @Pattern(regexp = "^\\+?[0-9]{10,15}$", message = "phone number must be 10-15 digits, optional + prefix") String phone,
        @NotBlank @Size(min = 2, max = 150) String fullName,
        @Size(min = 8, max = 128) String password,
        @NotNull UserType userType,
        @Size(max = 20) String referralCode) {}
