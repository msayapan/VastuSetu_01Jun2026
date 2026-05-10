package com.vastusetu.events;

import java.time.Instant;
import java.util.UUID;

public record UserEvent(
        UUID eventId,
        Instant occurredAt,
        String source,
        String correlationId,
        Action action,
        String userId,
        String email)
        implements DomainEvent {

    public enum Action {
        REGISTERED,
        PROFILE_UPDATED,
        KYC_SUBMITTED,
        KYC_VERIFIED,
        KYC_REJECTED,
        SUBSCRIPTION_UPGRADED,
        SUBSCRIPTION_CANCELLED,
        DEVICE_REGISTERED,
        BANNED,
        DELETED
    }
}
