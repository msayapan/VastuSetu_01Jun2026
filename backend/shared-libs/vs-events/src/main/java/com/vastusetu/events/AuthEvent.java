package com.vastusetu.events;

import java.time.Instant;
import java.util.UUID;

public record AuthEvent(
        UUID eventId,
        Instant occurredAt,
        String source,
        String correlationId,
        Action action,
        String userId,
        String deviceId,
        Integer riskScore)
        implements DomainEvent {

    public enum Action {
        LOGIN_SUCCESS,
        LOGIN_FAILED,
        MFA_TRIGGERED,
        MFA_PASSED,
        MFA_FAILED,
        SESSION_REVOKED,
        SUSPICIOUS_ACTIVITY_FLAGGED
    }
}
