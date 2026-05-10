package com.vastusetu.events;

import java.time.Instant;
import java.util.UUID;

public record SupportEvent(
        UUID eventId,
        Instant occurredAt,
        String source,
        String correlationId,
        Action action,
        String ticketId,
        String userId)
        implements DomainEvent {

    public enum Action {
        TICKET_CREATED,
        TICKET_ESCALATED,
        TICKET_ASSIGNED,
        TICKET_RESOLVED,
        TICKET_CLOSED,
        CHATBOT_INTERACTION
    }
}
