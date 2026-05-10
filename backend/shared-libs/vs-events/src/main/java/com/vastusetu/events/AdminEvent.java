package com.vastusetu.events;

import java.time.Instant;
import java.util.UUID;

public record AdminEvent(
        UUID eventId,
        Instant occurredAt,
        String source,
        String correlationId,
        Action action,
        String adminUserId,
        String targetEntityType,
        String targetEntityId,
        String reason)
        implements DomainEvent {

    public enum Action {
        USER_BANNED,
        USER_UNBANNED,
        PROPERTY_DELISTED,
        RISK_OVERRIDE,
        CONFIG_UPDATED,
        DATA_EXPORTED
    }
}
