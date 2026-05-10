package com.vastusetu.user.dto;

import com.vastusetu.user.entity.UserEntity;
import com.vastusetu.user.entity.UserEntity.AccountStatus;
import com.vastusetu.user.entity.UserEntity.KycStatus;
import com.vastusetu.user.entity.UserEntity.UserType;
import java.time.Instant;
import java.util.UUID;

public record UserResponse(
        UUID id,
        String email,
        String phone,
        String fullName,
        UserType userType,
        KycStatus kycStatus,
        AccountStatus accountStatus,
        boolean emailVerified,
        boolean phoneVerified,
        String referralCode,
        Instant createdAt) {

    public static UserResponse from(UserEntity user) {
        return new UserResponse(
                user.getId(),
                maskEmail(user.getEmailAddress()),
                maskPhone(user.getPhoneNumber()),
                user.getFullName(),
                user.getUserType(),
                user.getKycStatus(),
                user.getAccountStatus(),
                user.isEmailVerified(),
                user.isPhoneVerified(),
                user.getReferralCode(),
                user.getCreatedAt());
    }

    /** Returns email with the local part masked except first/last char (for log-safe display). */
    private static String maskEmail(String email) {
        if (email == null) return null;
        int at = email.indexOf('@');
        if (at <= 1) return email;
        String local = email.substring(0, at);
        String domain = email.substring(at);
        if (local.length() <= 2) return email;
        return local.charAt(0) + "***" + local.charAt(local.length() - 1) + domain;
    }

    private static String maskPhone(String phone) {
        if (phone == null || phone.length() < 4) return phone;
        return "***" + phone.substring(phone.length() - 4);
    }
}
