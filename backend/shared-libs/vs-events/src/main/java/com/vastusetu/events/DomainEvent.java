package com.vastusetu.events;

import com.fasterxml.jackson.annotation.JsonSubTypes;
import com.fasterxml.jackson.annotation.JsonTypeInfo;
import java.time.Instant;
import java.util.UUID;

/**
 * Base type for all VastuSetu Kafka events. Polymorphic deserialisation uses the {@code type}
 * property (sealed interface keeps the registered subtypes auditable).
 */
@JsonTypeInfo(use = JsonTypeInfo.Id.NAME, property = "type")
@JsonSubTypes({
    @JsonSubTypes.Type(value = UserEvent.class, name = "user"),
    @JsonSubTypes.Type(value = PropertyEvent.class, name = "property"),
    @JsonSubTypes.Type(value = PaymentEvent.class, name = "payment"),
    @JsonSubTypes.Type(value = AuthEvent.class, name = "auth"),
    @JsonSubTypes.Type(value = SupportEvent.class, name = "support"),
    @JsonSubTypes.Type(value = RewardEvent.class, name = "reward"),
    @JsonSubTypes.Type(value = AdminEvent.class, name = "admin"),
})
public sealed interface DomainEvent
        permits UserEvent, PropertyEvent, PaymentEvent, AuthEvent, SupportEvent, RewardEvent, AdminEvent {

    UUID eventId();

    Instant occurredAt();

    /** Source gateway that published this event. */
    String source();

    /** Stable correlation ID for request tracing across gateways. */
    String correlationId();
}
