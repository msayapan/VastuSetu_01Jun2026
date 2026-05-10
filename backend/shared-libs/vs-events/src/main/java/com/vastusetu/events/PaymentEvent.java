package com.vastusetu.events;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

public record PaymentEvent(
        UUID eventId,
        Instant occurredAt,
        String source,
        String correlationId,
        Action action,
        String orderId,
        String userId,
        BigDecimal amount,
        String currency)
        implements DomainEvent {

    public enum Action {
        ORDER_CREATED,
        PAYMENT_SUCCEEDED,
        PAYMENT_FAILED,
        REFUND_REQUESTED,
        REFUND_PROCESSED,
        RECONCILIATION_DISCREPANCY
    }
}
