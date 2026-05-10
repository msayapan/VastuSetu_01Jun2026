-- ─────────────────────────────────────────────────────────────────
-- VastuSetu — vs_auth schema (V1__init.sql)
-- Owner: vs-authentication-gateway
-- Generated: 2026-05-09
-- Total tables: 5
-- ─────────────────────────────────────────────────────────────────

USE vs_auth;

-- ─────────────────────────────────────────────────────────────────
-- VSRiskScoreTbl — calculated 5-component risk scores per event
-- NOTE: user_id is BINARY(16) referencing vs_user.VSUsersTbl(id);
--       no FK is enforced (cross-schema FKs forbidden — microservice ownership).
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSRiskScoreTbl (
    id                          BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    user_id                     BINARY(16)    NOT NULL,
    event_type                  ENUM('LOGIN','TRANSACTION','PASSWORD_RESET','MFA_CHALLENGE','PROFILE_CHANGE') NOT NULL,
    overall_score               INT           NOT NULL                COMMENT '0-100 composite risk score',
    risk_band                   ENUM('LOW','MEDIUM','HIGH','CRITICAL') NOT NULL,
    device_score                INT           NOT NULL DEFAULT 0,
    location_score              INT           NOT NULL DEFAULT 0,
    time_anomaly_score          INT           NOT NULL DEFAULT 0,
    behavior_score              INT           NOT NULL DEFAULT 0,
    ip_reputation_score         INT           NOT NULL DEFAULT 0,
    components_json             JSON          NULL                    COMMENT 'Detailed component breakdown',
    decision                    ENUM('ALLOW','MFA_REQUIRED','BLOCK','REVIEW') NOT NULL,
    decision_reason             VARCHAR(500)  NULL,
    ip_address                  VARCHAR(45)   NULL,
    device_id                   VARCHAR(128)  NULL,
    encrypted_payload           VARBINARY(512) NULL                   COMMENT 'AES-256-GCM ciphertext of raw inputs (rotating key)',
    expires_at                  DATETIME(6)   NULL                    COMMENT 'TTL for cached score (default 24h)',
    created_at                  DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at                  DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by                  VARCHAR(64)   NULL,
    updated_by                  VARCHAR(64)   NULL,
    version                     BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    INDEX idx_risk_user_id (user_id),
    INDEX idx_risk_event_type (event_type),
    INDEX idx_risk_band (risk_band),
    INDEX idx_risk_user_event (user_id, event_type, created_at),
    INDEX idx_risk_expires_at (expires_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSLoginHistoryTbl — login events (IP, device, location, score)
-- Retained 90 days per DPDP audit-trail requirement.
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSLoginHistoryTbl (
    id                  BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    user_id             BINARY(16)    NOT NULL,
    login_status        ENUM('SUCCESS','FAILED','BLOCKED','MFA_REQUIRED','MFA_FAILED') NOT NULL,
    failure_reason      VARCHAR(255)  NULL,
    auth_method         ENUM('PASSWORD','OTP','BIOMETRIC','SOCIAL_GOOGLE','SOCIAL_FACEBOOK','REFRESH_TOKEN') NOT NULL,
    ip_address          VARCHAR(45)   NULL,
    user_agent          VARCHAR(500)  NULL,
    device_id           VARCHAR(128)  NULL,
    device_type         ENUM('IOS','ANDROID','WEB','TABLET') NULL,
    geo_country         VARCHAR(100)  NULL,
    geo_city            VARCHAR(100)  NULL,
    geo_latitude        DECIMAL(10,7) NULL,
    geo_longitude       DECIMAL(10,7) NULL,
    risk_score_id       BINARY(16)    NULL,
    risk_score_value    INT           NULL,
    session_id          BINARY(16)    NULL,
    created_at          DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at          DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by          VARCHAR(64)   NULL,
    updated_by          VARCHAR(64)   NULL,
    version             BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    INDEX idx_login_user_id (user_id),
    INDEX idx_login_status (login_status),
    INDEX idx_login_user_created (user_id, created_at),
    INDEX idx_login_ip (ip_address),
    INDEX idx_login_risk_score (risk_score_id),
    CONSTRAINT fk_login_risk_score FOREIGN KEY (risk_score_id) REFERENCES VSRiskScoreTbl(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSSuspiciousActivityTbl — flagged events for manual review
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSSuspiciousActivityTbl (
    id                  BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    user_id             BINARY(16)    NOT NULL,
    activity_type       ENUM('IMPOSSIBLE_TRAVEL','BRUTE_FORCE','NEW_DEVICE_HIGH_VALUE','VPN_PROXY','BOT_BEHAVIOR','CREDENTIAL_STUFFING','OTHER') NOT NULL,
    severity            ENUM('LOW','MEDIUM','HIGH','CRITICAL') NOT NULL,
    description         VARCHAR(1000) NOT NULL,
    evidence_json       JSON          NULL,
    risk_score_id       BINARY(16)    NULL,
    review_status       ENUM('PENDING','UNDER_REVIEW','CONFIRMED','FALSE_POSITIVE','DISMISSED') NOT NULL DEFAULT 'PENDING',
    reviewed_by         VARCHAR(64)   NULL,
    reviewed_at         DATETIME(6)   NULL,
    review_notes        TEXT          NULL,
    auto_action_taken   ENUM('NONE','LOCKED','MFA_FORCED','SESSION_REVOKED','BANNED') NOT NULL DEFAULT 'NONE',
    created_at          DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at          DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by          VARCHAR(64)   NULL,
    updated_by          VARCHAR(64)   NULL,
    version             BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    INDEX idx_susp_user_id (user_id),
    INDEX idx_susp_activity_type (activity_type),
    INDEX idx_susp_review_status (review_status),
    INDEX idx_susp_severity (severity),
    INDEX idx_susp_risk_score (risk_score_id),
    CONSTRAINT fk_susp_risk_score FOREIGN KEY (risk_score_id) REFERENCES VSRiskScoreTbl(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSMFAChallengesTbl — OTP/MFA challenges with attempts and expiry
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSMFAChallengesTbl (
    id                  BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    user_id             BINARY(16)    NOT NULL,
    challenge_type      ENUM('SMS_OTP','EMAIL_OTP','TOTP','BACKUP_CODE','BIOMETRIC') NOT NULL,
    delivery_address    VARCHAR(255)  NULL                  COMMENT 'Phone or email used (masked in logs)',
    code_hash           VARCHAR(255)  NOT NULL              COMMENT 'BCrypt/SHA256 hash of OTP — never plaintext',
    purpose             ENUM('LOGIN','PASSWORD_RESET','TRANSACTION','PROFILE_CHANGE','DEVICE_REGISTRATION') NOT NULL,
    attempts            INT           NOT NULL DEFAULT 0,
    max_attempts        INT           NOT NULL DEFAULT 5,
    status              ENUM('PENDING','VERIFIED','EXPIRED','MAX_ATTEMPTS_EXCEEDED','CANCELLED') NOT NULL DEFAULT 'PENDING',
    expires_at          DATETIME(6)   NOT NULL,
    verified_at         DATETIME(6)   NULL,
    risk_score_id       BINARY(16)    NULL,
    created_at          DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at          DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by          VARCHAR(64)   NULL,
    updated_by          VARCHAR(64)   NULL,
    version             BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    INDEX idx_mfa_user_id (user_id),
    INDEX idx_mfa_status (status),
    INDEX idx_mfa_expires_at (expires_at),
    INDEX idx_mfa_user_purpose (user_id, purpose, status),
    INDEX idx_mfa_risk_score (risk_score_id),
    CONSTRAINT fk_mfa_risk_score FOREIGN KEY (risk_score_id) REFERENCES VSRiskScoreTbl(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSUserSessionsTbl — active JWT/refresh tokens, expiry tracking
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSUserSessionsTbl (
    id                      BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    user_id                 BINARY(16)    NOT NULL,
    access_token_jti        VARCHAR(64)   NOT NULL              COMMENT 'JWT ID claim (jti)',
    refresh_token_hash      VARCHAR(255)  NOT NULL              COMMENT 'SHA256 hash of refresh token',
    device_id               VARCHAR(128)  NULL,
    ip_address              VARCHAR(45)   NULL,
    user_agent              VARCHAR(500)  NULL,
    issued_at               DATETIME(6)   NOT NULL,
    access_expires_at       DATETIME(6)   NOT NULL              COMMENT 'Typically issued_at + 15 min',
    refresh_expires_at      DATETIME(6)   NOT NULL              COMMENT 'Typically issued_at + 7 days',
    last_refreshed_at       DATETIME(6)   NULL,
    refresh_count           INT           NOT NULL DEFAULT 0,
    revoked                 TINYINT(1)    NOT NULL DEFAULT 0,
    revoked_at              DATETIME(6)   NULL,
    revoked_reason          VARCHAR(255)  NULL,
    risk_score_at_issue     INT           NULL,
    created_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by              VARCHAR(64)   NULL,
    updated_by              VARCHAR(64)   NULL,
    version                 BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    UNIQUE KEY uk_sessions_jti (access_token_jti),
    UNIQUE KEY uk_sessions_refresh_hash (refresh_token_hash),
    INDEX idx_sessions_user_id (user_id),
    INDEX idx_sessions_revoked (revoked),
    INDEX idx_sessions_refresh_expires (refresh_expires_at),
    INDEX idx_sessions_user_active (user_id, revoked, refresh_expires_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
