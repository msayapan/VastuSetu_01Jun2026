-- ─────────────────────────────────────────────────────────────────
-- VastuSetu — vs_advertising schema (V1__init.sql)
-- Owner: vs-advertising-gateway
-- Generated: 2026-05-09
-- Total tables: 4
-- ─────────────────────────────────────────────────────────────────

USE vs_advertising;

-- ─────────────────────────────────────────────────────────────────
-- VSAdvertiserAccountTbl — advertiser entity, credit balance
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSAdvertiserAccountTbl (
    id                          BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    user_id                     BINARY(16)    NOT NULL              COMMENT 'FK to vs_user (no cross-schema FK)',
    advertiser_name             VARCHAR(255)  NOT NULL,
    legal_entity_name           VARCHAR(255)  NULL,
    advertiser_type             ENUM('AGENT','BUILDER','BROKER','SERVICE_PROVIDER','OTHER') NOT NULL,
    contact_email               VARCHAR(255)  NOT NULL,
    contact_phone               VARCHAR(20)   NULL,
    gstin_encrypted             VARBINARY(512) NULL                 COMMENT 'AES-256-GCM ciphertext; encrypt via AesGcmEncryptor',
    pan_number_encrypted        VARBINARY(512) NULL                 COMMENT 'AES-256-GCM ciphertext; encrypt via AesGcmEncryptor',
    billing_address             VARCHAR(500)  NULL,
    billing_state_code          VARCHAR(5)    NULL,
    credit_balance_paise        BIGINT        NOT NULL DEFAULT 0,
    lifetime_spend_paise        BIGINT        NOT NULL DEFAULT 0,
    payment_method              ENUM('PREPAID','POSTPAID','INVOICE') NOT NULL DEFAULT 'PREPAID',
    credit_limit_paise          BIGINT        NOT NULL DEFAULT 0,
    status                      ENUM('PENDING_KYC','ACTIVE','SUSPENDED','CLOSED') NOT NULL DEFAULT 'PENDING_KYC',
    auto_topup_enabled          TINYINT(1)    NOT NULL DEFAULT 0,
    auto_topup_threshold_paise  BIGINT        NULL,
    auto_topup_amount_paise     BIGINT        NULL,
    created_at                  DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at                  DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by                  VARCHAR(64)   NULL,
    updated_by                  VARCHAR(64)   NULL,
    version                     BIGINT        NOT NULL DEFAULT 0,
    deleted_at                  DATETIME(6)   NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_advertiser_user (user_id),
    INDEX idx_advertiser_status (status),
    INDEX idx_advertiser_type (advertiser_type),
    INDEX idx_advertiser_deleted_at (deleted_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSAdCampaignsTbl — campaigns: budget, schedule, targeting
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSAdCampaignsTbl (
    id                          BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    advertiser_id               BINARY(16)    NOT NULL,
    campaign_name               VARCHAR(255)  NOT NULL,
    campaign_type               ENUM('SPONSORED_LISTING','SEARCH_BANNER','HOMEPAGE_FEATURE','SIDEBAR') NOT NULL,
    objective                   ENUM('IMPRESSIONS','CLICKS','LEADS','VIEWS') NOT NULL DEFAULT 'CLICKS',
    daily_budget_paise          BIGINT        NOT NULL,
    total_budget_paise          BIGINT        NOT NULL,
    spent_paise                 BIGINT        NOT NULL DEFAULT 0,
    daily_spent_paise           BIGINT        NOT NULL DEFAULT 0,
    daily_spent_reset_at        DATE          NULL,
    bid_strategy                ENUM('CPC_MANUAL','CPM','AUTO_BID','TARGET_CPA') NOT NULL DEFAULT 'CPC_MANUAL',
    max_bid_paise               BIGINT        NULL,
    start_date                  DATE          NOT NULL,
    end_date                    DATE          NULL,
    targeting_cities_json       JSON          NULL              COMMENT 'Array of city names',
    targeting_property_types    JSON          NULL,
    targeting_price_min_paise   BIGINT        NULL,
    targeting_price_max_paise   BIGINT        NULL,
    excluded_audiences_json     JSON          NULL,
    status                      ENUM('DRAFT','PENDING_APPROVAL','ACTIVE','PAUSED','BUDGET_EXHAUSTED','ENDED','REJECTED') NOT NULL DEFAULT 'DRAFT',
    rejection_reason            VARCHAR(500)  NULL,
    created_at                  DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at                  DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by                  VARCHAR(64)   NULL,
    updated_by                  VARCHAR(64)   NULL,
    version                     BIGINT        NOT NULL DEFAULT 0,
    deleted_at                  DATETIME(6)   NULL,
    PRIMARY KEY (id),
    INDEX idx_campaigns_advertiser (advertiser_id),
    INDEX idx_campaigns_status (status),
    INDEX idx_campaigns_type (campaign_type),
    INDEX idx_campaigns_dates (start_date, end_date, status),
    INDEX idx_campaigns_deleted_at (deleted_at),
    CONSTRAINT fk_campaigns_advertiser FOREIGN KEY (advertiser_id) REFERENCES VSAdvertiserAccountTbl(id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSAdBidsTbl — bid amount per property/campaign for search ranking
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSAdBidsTbl (
    id                  BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    campaign_id         BINARY(16)    NOT NULL,
    property_id         BINARY(16)    NULL                COMMENT 'FK to vs_property (no cross-schema FK)',
    keyword             VARCHAR(150)  NULL                COMMENT 'For search-banner bids',
    placement           ENUM('SEARCH_TOP','SEARCH_INLINE','HOMEPAGE','SIDEBAR','PROPERTY_DETAIL') NOT NULL,
    bid_amount_paise    BIGINT        NOT NULL,
    bid_type            ENUM('CPC','CPM','CPL') NOT NULL DEFAULT 'CPC',
    quality_score       DECIMAL(4,2)  NULL                COMMENT '0.00–10.00',
    is_active           TINYINT(1)    NOT NULL DEFAULT 1,
    active_until        DATETIME(6)   NULL,
    impressions_so_far  BIGINT        NOT NULL DEFAULT 0,
    clicks_so_far       BIGINT        NOT NULL DEFAULT 0,
    created_at          DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at          DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by          VARCHAR(64)   NULL,
    updated_by          VARCHAR(64)   NULL,
    version             BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    INDEX idx_bids_campaign (campaign_id),
    INDEX idx_bids_property (property_id),
    INDEX idx_bids_active (is_active, active_until),
    INDEX idx_bids_placement_amount (placement, bid_amount_paise, is_active),
    CONSTRAINT fk_bids_campaign FOREIGN KEY (campaign_id) REFERENCES VSAdCampaignsTbl(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSAdPerformanceTbl — daily campaign performance: impressions, clicks
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSAdPerformanceTbl (
    id                      BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    campaign_id             BINARY(16)    NOT NULL,
    bid_id                  BINARY(16)    NULL,
    property_id             BINARY(16)    NULL,
    snapshot_date           DATE          NOT NULL,
    placement               VARCHAR(50)   NULL,
    impressions             BIGINT        NOT NULL DEFAULT 0,
    clicks                  BIGINT        NOT NULL DEFAULT 0,
    leads                   BIGINT        NOT NULL DEFAULT 0,
    conversions             BIGINT        NOT NULL DEFAULT 0,
    spend_paise             BIGINT        NOT NULL DEFAULT 0,
    cpc_paise               BIGINT        NULL,
    cpm_paise               BIGINT        NULL,
    ctr                     DECIMAL(7,4)  NULL              COMMENT 'clicks / impressions',
    conversion_rate         DECIMAL(7,4)  NULL,
    revenue_attributed_paise BIGINT       NULL,
    created_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by              VARCHAR(64)   NULL,
    updated_by              VARCHAR(64)   NULL,
    version                 BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    UNIQUE KEY uk_perf_campaign_bid_date (campaign_id, bid_id, snapshot_date),
    INDEX idx_perf_campaign (campaign_id),
    INDEX idx_perf_date (snapshot_date),
    INDEX idx_perf_campaign_date (campaign_id, snapshot_date),
    INDEX idx_perf_property (property_id),
    CONSTRAINT fk_perf_campaign FOREIGN KEY (campaign_id) REFERENCES VSAdCampaignsTbl(id) ON DELETE CASCADE,
    CONSTRAINT fk_perf_bid FOREIGN KEY (bid_id) REFERENCES VSAdBidsTbl(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
