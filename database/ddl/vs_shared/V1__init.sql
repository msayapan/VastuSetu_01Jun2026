-- ─────────────────────────────────────────────────────────────────
-- VastuSetu — vs_shared schema (V1__init.sql)
-- Owner: shared (cross-cutting reference data)
-- Generated: 2026-05-09
-- Total tables: 2
-- Loaded by docker-compose at first MySQL container start; not
-- managed by per-gateway Flyway.
-- ─────────────────────────────────────────────────────────────────

USE vs_shared;

-- ─────────────────────────────────────────────────────────────────
-- VSConfigurationTbl — platform-wide feature flags & config
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSConfigurationTbl (
    id              BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    config_key      VARCHAR(150)  NOT NULL,
    config_type     ENUM('FEATURE_FLAG','RATE_LIMIT','THRESHOLD','STRING','NUMERIC','BOOLEAN','JSON') NOT NULL,
    value_string    VARCHAR(2000) NULL,
    value_json      JSON          NULL,
    value_numeric   DECIMAL(20,6) NULL,
    value_boolean   TINYINT(1)    NULL,
    is_active       TINYINT(1)    NOT NULL DEFAULT 1,
    description     VARCHAR(1000) NULL,
    environment     ENUM('DEV','STAGING','PROD','ALL') NOT NULL DEFAULT 'ALL',
    last_modified_by VARCHAR(64)  NULL,
    created_at      DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at      DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by      VARCHAR(64)   NULL,
    updated_by      VARCHAR(64)   NULL,
    version         BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    UNIQUE KEY uk_shared_config_key_env (config_key, environment),
    INDEX idx_shared_config_active (is_active),
    INDEX idx_shared_config_type (config_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSReraStatesTbl — Indian states/UTs with RERA portal info
-- Seeded by /database/seed/rera_states.sql (28 states + 8 UTs).
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSReraStatesTbl (
    id                      BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    state_code              VARCHAR(5)    NOT NULL                COMMENT 'ISO-style 2-letter code, e.g. MH, KA',
    state_name              VARCHAR(100)  NOT NULL,
    state_type              ENUM('STATE','UT') NOT NULL DEFAULT 'STATE',
    rera_authority_name     VARCHAR(255)  NULL                    COMMENT 'e.g. MahaRERA, K-RERA',
    rera_portal_url         VARCHAR(500)  NULL,
    api_provider            ENUM('SurePass.io','manual_scrape','portal_lookup','none') NOT NULL DEFAULT 'manual_scrape',
    api_endpoint            VARCHAR(500)  NULL,
    daily_quota             INT           NULL                    COMMENT 'Approx daily API quota',
    has_active_rera         TINYINT(1)    NOT NULL DEFAULT 1,
    is_active               TINYINT(1)    NOT NULL DEFAULT 1,
    notes                   VARCHAR(1000) NULL,
    created_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by              VARCHAR(64)   NULL,
    updated_by              VARCHAR(64)   NULL,
    version                 BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    UNIQUE KEY uk_rera_state_code (state_code),
    UNIQUE KEY uk_rera_state_name (state_name),
    INDEX idx_rera_state_active (is_active),
    INDEX idx_rera_state_provider (api_provider)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
