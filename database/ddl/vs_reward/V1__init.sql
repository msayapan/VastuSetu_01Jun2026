-- ─────────────────────────────────────────────────────────────────
-- VastuSetu — vs_reward schema (V1__init.sql)
-- Owner: vs-reward-gateway
-- Generated: 2026-05-09
-- Total tables: 4
-- 5-Star Trust Model — normalised: a rating row in VSCustomerRatingsTbl
-- has a child rating-per-category row keyed by category_id (FK to
-- VSStarCategoriesTbl). Each per-category row stores stars (1..5).
-- ─────────────────────────────────────────────────────────────────

USE vs_reward;

-- ─────────────────────────────────────────────────────────────────
-- VSStarCategoriesTbl — 5 reference rows (Building Quality, Service…)
-- Seeded by /database/seed/star_categories.sql
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSStarCategoriesTbl (
    id              BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    category_code   VARCHAR(40)   NOT NULL                  COMMENT 'BUILDING_QUALITY, SERVICE_QUALITY, LOCATION, PRICE_VALUE, TRANSPARENCY',
    category_name   VARCHAR(100)  NOT NULL,
    description     VARCHAR(500)  NULL,
    display_order   INT           NOT NULL DEFAULT 0,
    weight          DECIMAL(4,3)  NOT NULL DEFAULT 0.200    COMMENT 'Weighting in overall star avg (default equal 0.2)',
    is_active       TINYINT(1)    NOT NULL DEFAULT 1,
    created_at      DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at      DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by      VARCHAR(64)   NULL,
    updated_by      VARCHAR(64)   NULL,
    version         BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    UNIQUE KEY uk_star_code (category_code),
    INDEX idx_star_active_order (is_active, display_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSCustomerRatingsTbl — one row per (rater, entity); review text
-- Per-category stars stored in VSCustomerRatingCategoriesTbl below.
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSCustomerRatingsTbl (
    id                      BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    rater_user_id           BINARY(16)    NOT NULL                COMMENT 'FK to vs_user (no cross-schema FK)',
    entity_type             ENUM('BUILDER','AGENT','PROPERTY','SERVICE_PROVIDER') NOT NULL,
    entity_id               BINARY(16)    NOT NULL,
    overall_stars           DECIMAL(3,2)  NOT NULL                COMMENT 'Computed weighted avg of 5 categories (0.00–5.00)',
    review_title            VARCHAR(255)  NULL,
    review_body             TEXT          NULL,
    photo_s3_keys_json      JSON          NULL                    COMMENT 'Array of S3 keys',
    transaction_verified    TINYINT(1)    NOT NULL DEFAULT 0      COMMENT 'Verified the rater actually transacted with entity',
    transaction_id          BINARY(16)    NULL,
    visibility              ENUM('PUBLIC','HIDDEN_PENDING_DISPUTE','HIDDEN_REMOVED','UNVERIFIED_FILTER') NOT NULL DEFAULT 'PUBLIC',
    helpful_count           INT           NOT NULL DEFAULT 0,
    flagged_count           INT           NOT NULL DEFAULT 0,
    moderation_status       ENUM('AUTO_APPROVED','MANUAL_REVIEW','APPROVED','REJECTED','SPAM') NOT NULL DEFAULT 'AUTO_APPROVED',
    spam_score              DECIMAL(5,4)  NULL,
    created_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by              VARCHAR(64)   NULL,
    updated_by              VARCHAR(64)   NULL,
    version                 BIGINT        NOT NULL DEFAULT 0,
    deleted_at              DATETIME(6)   NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_rating_user_entity (rater_user_id, entity_type, entity_id),
    INDEX idx_rating_entity (entity_type, entity_id),
    INDEX idx_rating_rater (rater_user_id),
    INDEX idx_rating_visibility (visibility),
    INDEX idx_rating_moderation (moderation_status),
    INDEX idx_rating_entity_visible (entity_type, entity_id, visibility, deleted_at),
    INDEX idx_rating_deleted_at (deleted_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSCustomerRatingCategoriesTbl — child of VSCustomerRatingsTbl
-- Stores 5 stars-per-category rows per parent rating.
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSCustomerRatingCategoriesTbl (
    id              BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    rating_id       BINARY(16)    NOT NULL,
    category_id     BINARY(16)    NOT NULL,
    stars           TINYINT       NOT NULL                COMMENT '1..5',
    notes           VARCHAR(500)  NULL,
    created_at      DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at      DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by      VARCHAR(64)   NULL,
    updated_by      VARCHAR(64)   NULL,
    version         BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    UNIQUE KEY uk_rating_cat (rating_id, category_id),
    INDEX idx_rating_cat_rating (rating_id),
    INDEX idx_rating_cat_category (category_id),
    CONSTRAINT chk_stars_range CHECK (stars BETWEEN 1 AND 5),
    CONSTRAINT fk_rating_cat_rating FOREIGN KEY (rating_id) REFERENCES VSCustomerRatingsTbl(id) ON DELETE CASCADE,
    CONSTRAINT fk_rating_cat_category FOREIGN KEY (category_id) REFERENCES VSStarCategoriesTbl(id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSRewardsTbl — aggregated entity ratings (denormalised summary)
-- One row per (entity_type, entity_id) with running averages.
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSRewardsTbl (
    id                          BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    entity_type                 ENUM('BUILDER','AGENT','PROPERTY','SERVICE_PROVIDER') NOT NULL,
    entity_id                   BINARY(16)    NOT NULL,
    overall_avg_stars           DECIMAL(3,2)  NOT NULL DEFAULT 0.00,
    review_count                INT           NOT NULL DEFAULT 0,
    verified_review_count       INT           NOT NULL DEFAULT 0,
    avg_building_quality        DECIMAL(3,2)  NULL,
    avg_service_quality         DECIMAL(3,2)  NULL,
    avg_location                DECIMAL(3,2)  NULL,
    avg_price_value             DECIMAL(3,2)  NULL,
    avg_transparency            DECIMAL(3,2)  NULL,
    trust_band                  ENUM('UNRATED','LOW','MEDIUM','HIGH','TOP_TIER') NOT NULL DEFAULT 'UNRATED',
    last_review_at              DATETIME(6)   NULL,
    last_recomputed_at          DATETIME(6)   NULL,
    created_at                  DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at                  DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by                  VARCHAR(64)   NULL,
    updated_by                  VARCHAR(64)   NULL,
    version                     BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    UNIQUE KEY uk_rewards_entity (entity_type, entity_id),
    INDEX idx_rewards_entity_type (entity_type),
    INDEX idx_rewards_avg_stars (overall_avg_stars),
    INDEX idx_rewards_trust_band (trust_band),
    INDEX idx_rewards_leaderboard (entity_type, overall_avg_stars, review_count)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSReviewDisputesTbl — disputed reviews + admin resolution
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSReviewDisputesTbl (
    id                  BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    rating_id           BINARY(16)    NOT NULL,
    raised_by_user_id   BINARY(16)    NOT NULL                COMMENT 'Entity owner or admin',
    raised_by_role      ENUM('ENTITY_OWNER','ADMIN','SYSTEM') NOT NULL,
    reason_code         ENUM('FALSE_CLAIM','DEFAMATORY','SPAM','OFF_TOPIC','PRIVATE_INFO','PROFANITY','PAID_REVIEW','OTHER') NOT NULL,
    reason_description  TEXT          NOT NULL,
    evidence_json       JSON          NULL,
    status              ENUM('SUBMITTED','UNDER_REVIEW','UPHELD','OVERRULED','MODIFIED','WITHDRAWN') NOT NULL DEFAULT 'SUBMITTED',
    admin_decision      ENUM('REMOVE','RETAIN','MODIFY','HIDE_PENDING') NULL,
    admin_notes         TEXT          NULL,
    decided_by          VARCHAR(64)   NULL,
    decided_at          DATETIME(6)   NULL,
    notified_at         DATETIME(6)   NULL,
    created_at          DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at          DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by          VARCHAR(64)   NULL,
    updated_by          VARCHAR(64)   NULL,
    version             BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    INDEX idx_disputes_rating (rating_id),
    INDEX idx_disputes_status (status),
    INDEX idx_disputes_raised_by (raised_by_user_id),
    CONSTRAINT fk_disputes_rating FOREIGN KEY (rating_id) REFERENCES VSCustomerRatingsTbl(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
