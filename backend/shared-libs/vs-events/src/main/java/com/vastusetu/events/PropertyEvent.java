package com.vastusetu.events;

import java.time.Instant;
import java.util.UUID;

public record PropertyEvent(
        UUID eventId,
        Instant occurredAt,
        String source,
        String correlationId,
        Action action,
        String propertyId,
        String sellerId,
        String reraNumber)
        implements DomainEvent {

    public enum Action {
        CREATED,
        UPDATED,
        VERIFIED,
        DELISTED,
        RERA_VALIDATION_FAILED,
        DUPLICATE_DETECTED,
        REINDEXED
    }
}
