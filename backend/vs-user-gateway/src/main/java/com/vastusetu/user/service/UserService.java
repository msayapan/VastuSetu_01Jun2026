package com.vastusetu.user.service;

import com.vastusetu.common.exception.BusinessException;
import com.vastusetu.events.Topics;
import com.vastusetu.events.UserEvent;
import com.vastusetu.user.dto.RegisterUserRequest;
import com.vastusetu.user.entity.UserEntity;
import com.vastusetu.user.entity.UserEntity.AccountStatus;
import com.vastusetu.user.entity.UserEntity.KycStatus;
import com.vastusetu.user.repository.UserRepository;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.PageRequest;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Slf4j
@Service
@RequiredArgsConstructor
public class UserService {

    private static final int REFERRAL_CODE_LENGTH = 8;

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final KafkaTemplate<String, Object> kafkaTemplate;

    @Transactional
    public UserEntity register(RegisterUserRequest req) {
        if (userRepository.existsByEmailAddress(req.email())) {
            throw BusinessException.conflict(
                    "EMAIL_ALREADY_REGISTERED", "An account with this email already exists");
        }
        if (userRepository.existsByPhoneNumber(req.phone())) {
            throw BusinessException.conflict(
                    "PHONE_ALREADY_REGISTERED", "An account with this phone number already exists");
        }

        UUID referredBy = null;
        if (req.referralCode() != null && !req.referralCode().isBlank()) {
            referredBy =
                    userRepository
                            .findByReferralCode(req.referralCode())
                            .map(UserEntity::getId)
                            .orElseThrow(
                                    () ->
                                            BusinessException.badRequest(
                                                    "INVALID_REFERRAL_CODE", "Referral code not recognised"));
        }

        UserEntity user =
                UserEntity.builder()
                        .emailAddress(req.email())
                        .phoneNumber(req.phone())
                        .fullName(req.fullName())
                        .passwordHash(req.password() != null ? passwordEncoder.encode(req.password()) : null)
                        .userType(req.userType())
                        .kycStatus(KycStatus.NOT_STARTED)
                        .accountStatus(AccountStatus.ACTIVE)
                        .emailVerified(false)
                        .phoneVerified(false)
                        .referralCode(generateReferralCode())
                        .referredByUserId(referredBy)
                        .build();

        UserEntity saved = userRepository.save(user);
        publish(
                new UserEvent(
                        UUID.randomUUID(),
                        Instant.now(),
                        "vs-user-gateway",
                        UUID.randomUUID().toString(),
                        UserEvent.Action.REGISTERED,
                        saved.getId().toString(),
                        saved.getEmailAddress()));
        log.info("User registered: id={} type={}", saved.getId(), saved.getUserType());
        return saved;
    }

    @Transactional(readOnly = true)
    public UserEntity getByIdOrThrow(UUID id) {
        return userRepository
                .findById(id)
                .filter(u -> u.getDeletedAt() == null)
                .orElseThrow(() -> BusinessException.notFound("User", id));
    }

    @Transactional(readOnly = true)
    public Optional<UserEntity> findByEmail(String email) {
        return userRepository.findByEmailAddress(email).filter(u -> u.getDeletedAt() == null);
    }

    @Transactional(readOnly = true)
    public List<UserEntity> search(String query, int page, int size) {
        return userRepository.searchActiveUsers(query, PageRequest.of(page, Math.min(size, 100)));
    }

    @Transactional
    public void recordLogin(UUID userId) {
        UserEntity user = getByIdOrThrow(userId);
        user.setLastLoginAt(Instant.now());
    }

    @Transactional
    public UserEntity softDelete(UUID userId) {
        UserEntity user = getByIdOrThrow(userId);
        user.setDeletedAt(Instant.now());
        user.setAccountStatus(AccountStatus.DEACTIVATED);
        publish(
                new UserEvent(
                        UUID.randomUUID(),
                        Instant.now(),
                        "vs-user-gateway",
                        UUID.randomUUID().toString(),
                        UserEvent.Action.DELETED,
                        userId.toString(),
                        user.getEmailAddress()));
        return user;
    }

    private String generateReferralCode() {
        // Simple referral code; for production we'd ensure cryptographic randomness + uniqueness
        return UUID.randomUUID().toString().replace("-", "").substring(0, REFERRAL_CODE_LENGTH).toUpperCase();
    }

    private void publish(UserEvent event) {
        try {
            kafkaTemplate.send(Topics.USERS, event.userId(), event);
        } catch (Exception e) {
            log.warn("Failed to publish user event {} for user {}", event.action(), event.userId(), e);
        }
    }
}
