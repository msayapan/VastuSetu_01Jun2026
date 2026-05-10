package com.vastusetu.events;

/**
 * Kafka topic constants. All cross-gateway events flow through these topics; per the design doc,
 * each gateway publishes to its own topic and any gateway can subscribe.
 */
public final class Topics {

    public static final String USERS = "vastusetu.users.events";
    public static final String AUTH = "vastusetu.auth.events";
    public static final String PROPERTIES = "vastusetu.properties.events";
    public static final String NAVIGATION = "vastusetu.navigation.events";
    public static final String PAYMENTS = "vastusetu.payments.events";
    public static final String SUPPORT = "vastusetu.support.events";
    public static final String REWARDS = "vastusetu.rewards.events";
    public static final String ADMIN = "vastusetu.admin.events";
    public static final String ADS = "vastusetu.ads.events";
    public static final String FETCHER = "vastusetu.fetcher.events";

    /** Dead-letter queue for events that exhausted retries. */
    public static final String DLQ = "vastusetu.dlq";

    private Topics() {}
}
