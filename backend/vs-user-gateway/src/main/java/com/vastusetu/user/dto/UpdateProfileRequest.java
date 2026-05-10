package com.vastusetu.user.dto;

import com.vastusetu.user.entity.UserProfileEntity.Gender;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import java.time.LocalDate;

public record UpdateProfileRequest(
        @Size(max = 500) String avatarUrl,
        @Size(max = 2000) String bio,
        LocalDate dateOfBirth,
        Gender gender,
        @Size(max = 100) String occupation,
        @Size(max = 255) String addressLine1,
        @Size(max = 255) String addressLine2,
        @Size(max = 100) String city,
        @Size(max = 100) String state,
        @Pattern(regexp = "^[0-9]{6}$", message = "Indian PIN code must be 6 digits") String postalCode,
        @Size(max = 10) String languagePref) {}
