package com.vastusetu.events;

import java.time.Instant;
import java.util.UUID;

public record RewardEvent(
        UUID eventId,
        Instant occurredAt,
        String source,
        String correlationId,
        Action action,
        String entityId,
        String reviewerId,
        Integer overallStars)
        implements DomainEvent {

    public enum Action {
        REVIEW_SUBMITTED,
        REVIEW_APPROVED,
        REVIEW_REJECTED,
        REVIEW_DISPUTED,
        SCORE_RECOMPUTED
    }
}
