package com.vastusetu.user.service;

import com.vastusetu.common.exception.BusinessException;
import com.vastusetu.user.dto.UpdateProfileRequest;
import com.vastusetu.user.entity.UserProfileEntity;
import com.vastusetu.user.repository.UserProfileRepository;
import java.util.UUID;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class UserProfileService {

    private final UserProfileRepository profileRepository;
    private final UserService userService;

    @Transactional(readOnly = true)
    public UserProfileEntity getByUserId(UUID userId) {
        userService.getByIdOrThrow(userId);
        return profileRepository
                .findByUserId(userId)
                .orElseThrow(() -> BusinessException.notFound("UserProfile", userId));
    }

    @Transactional
    public UserProfileEntity upsert(UUID userId, UpdateProfileRequest req) {
        userService.getByIdOrThrow(userId);

        UserProfileEntity profile =
                profileRepository
                        .findByUserId(userId)
                        .orElseGet(() -> UserProfileEntity.builder().userId(userId).build());

        if (req.avatarUrl() != null) profile.setAvatarUrl(req.avatarUrl());
        if (req.bio() != null) profile.setBio(req.bio());
        if (req.dateOfBirth() != null) profile.setDateOfBirth(req.dateOfBirth());
        if (req.gender() != null) profile.setGender(req.gender());
        if (req.occupation() != null) profile.setOccupation(req.occupation());
        if (req.addressLine1() != null) profile.setAddressLine1(req.addressLine1());
        if (req.addressLine2() != null) profile.setAddressLine2(req.addressLine2());
        if (req.city() != null) profile.setCity(req.city());
        if (req.state() != null) profile.setState(req.state());
        if (req.postalCode() != null) profile.setPostalCode(req.postalCode());
        if (req.languagePref() != null) profile.setLanguagePref(req.languagePref());

        return profileRepository.save(profile);
    }
}
