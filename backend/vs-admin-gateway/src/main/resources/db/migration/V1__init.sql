-- ─────────────────────────────────────────────────────────────────
-- VastuSetu — vs_admin schema (V1__init.sql)
-- Owner: vs-admin-gateway
-- Generated: 2026-05-09
-- Total tables: 4
-- ─────────────────────────────────────────────────────────────────

USE vs_admin;

-- ─────────────────────────────────────────────────────────────────
-- VSAdminConfigTbl — feature flags, rate limits, SLA thresholds
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSAdminConfigTbl (
    id                  BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    config_key          VARCHAR(150)  NOT NULL,
    config_scope        ENUM('GLOBAL','GATEWAY','ENV','TENANT') NOT NULL DEFAULT 'GLOBAL',
    gateway_name        VARCHAR(80)   NULL                COMMENT 'When scope=GATEWAY',
    config_type         ENUM('FEATURE_FLAG','RATE_LIMIT','SLA_THRESHOLD','API_KEY_REF','NUMERIC','STRING','JSON','BOOLEAN') NOT NULL,
    value_string        VARCHAR(2000) NULL,
    value_json          JSON          NULL,
    value_numeric       DECIMAL(20,6) NULL,
    value_boolean       TINYINT(1)    NULL,
    is_active           TINYINT(1)    NOT NULL DEFAULT 1,
    description         VARCHAR(1000) NULL,
    last_modified_by    VARCHAR(64)   NULL,
    created_at          DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at          DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by          VARCHAR(64)   NULL,
    updated_by          VARCHAR(64)   NULL,
    version             BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    UNIQUE KEY uk_admin_config_key (config_key, config_scope, gateway_name),
    INDEX idx_admin_config_scope (config_scope),
    INDEX idx_admin_config_type (config_type),
    INDEX idx_admin_config_active (is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSAdminAuditLogTbl — every admin action: who/what/when/why
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSAdminAuditLogTbl (
    id                  BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    admin_user_id       BINARY(16)    NOT NULL,
    admin_email         VARCHAR(255)  NULL,
    action_type         ENUM('USER_BAN','USER_UNBAN','PROPERTY_DELIST','RISK_OVERRIDE','REFUND_APPROVE','REFUND_REJECT','CONFIG_UPDATE','REVIEW_REMOVE','PII_ACCESS','EXPORT_TRIGGER','IMPERSONATE','OTHER') NOT NULL,
    target_entity_type  VARCHAR(80)   NOT NULL                COMMENT 'e.g. USER, PROPERTY, PAYMENT, REVIEW',
    target_entity_id    BINARY(16)    NULL,
    target_entity_label VARCHAR(255)  NULL,
    reason              VARCHAR(1000) NOT NULL                COMMENT 'Mandatory — system enforces non-empty',
    before_state_json   JSON          NULL,
    after_state_json    JSON          NULL,
    ip_address          VARCHAR(45)   NULL,
    user_agent          VARCHAR(500)  NULL,
    succeeded           TINYINT(1)    NOT NULL DEFAULT 1,
    error_message       TEXT          NULL,
    created_at          DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at          DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by          VARCHAR(64)   NULL,
    updated_by          VARCHAR(64)   NULL,
    version             BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    INDEX idx_audit_admin (admin_user_id),
    INDEX idx_audit_action (action_type),
    INDEX idx_audit_target (target_entity_type, target_entity_id),
    INDEX idx_audit_admin_action_time (admin_user_id, action_type, created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSAdminAlertsTbl — active alerts (SLA breaches, error spikes)
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSAdminAlertsTbl (
    id                  BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    alert_code          VARCHAR(80)   NOT NULL                COMMENT 'e.g. P95_LATENCY_HIGH, ERROR_RATE_SPIKE',
    severity            ENUM('INFO','WARNING','HIGH','CRITICAL') NOT NULL,
    source_gateway      VARCHAR(80)   NULL,
    title               VARCHAR(255)  NOT NULL,
    description         TEXT          NULL,
    metric_name         VARCHAR(100)  NULL,
    metric_value        DECIMAL(20,6) NULL,
    threshold_value     DECIMAL(20,6) NULL,
    status              ENUM('OPEN','ACKNOWLEDGED','IN_PROGRESS','RESOLVED','SUPPRESSED') NOT NULL DEFAULT 'OPEN',
    assigned_to         VARCHAR(64)   NULL,
    acknowledged_by     VARCHAR(64)   NULL,
    acknowledged_at     DATETIME(6)   NULL,
    resolved_by         VARCHAR(64)   NULL,
    resolved_at         DATETIME(6)   NULL,
    resolution_notes    TEXT          NULL,
    suppressed_until    DATETIME(6)   NULL,
    notified_channels   JSON          NULL                COMMENT 'Array: SLACK, PAGERDUTY, EMAIL',
    fingerprint         VARCHAR(128)  NULL                COMMENT 'Hash for de-duplication',
    occurrence_count    INT           NOT NULL DEFAULT 1,
    first_seen_at       DATETIME(6)   NOT NULL,
    last_seen_at        DATETIME(6)   NOT NULL,
    created_at          DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at          DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by          VARCHAR(64)   NULL,
    updated_by          VARCHAR(64)   NULL,
    version             BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    UNIQUE KEY uk_alerts_fingerprint (fingerprint),
    INDEX idx_alerts_status (status),
    INDEX idx_alerts_severity (severity),
    INDEX idx_alerts_gateway (source_gateway),
    INDEX idx_alerts_assigned (assigned_to),
    INDEX idx_alerts_status_severity (status, severity)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSMetricsCacheTbl — hourly snapshots of platform metrics
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSMetricsCacheTbl (
    id                      BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    snapshot_at             DATETIME(6)   NOT NULL              COMMENT 'Hourly bucket aligned to top-of-hour',
    metric_name             VARCHAR(150)  NOT NULL,
    gateway_name            VARCHAR(80)   NULL,
    dimension_key           VARCHAR(150)  NULL                COMMENT 'e.g. city=Mumbai, tier=PREMIUM',
    metric_value            DECIMAL(20,6) NOT NULL,
    metric_unit             VARCHAR(20)   NULL                COMMENT 'count, ms, paise, %',
    metric_type             ENUM('COUNTER','GAUGE','HISTOGRAM_P50','HISTOGRAM_P95','HISTOGRAM_P99','RATE') NOT NULL,
    metadata_json           JSON          NULL,
    created_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by              VARCHAR(64)   NULL,
    updated_by              VARCHAR(64)   NULL,
    version                 BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    UNIQUE KEY uk_metrics_snapshot (snapshot_at, metric_name, gateway_name, dimension_key),
    INDEX idx_metrics_snapshot (snapshot_at),
    INDEX idx_metrics_name_time (metric_name, snapshot_at),
    INDEX idx_metrics_gateway_time (gateway_name, snapshot_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
