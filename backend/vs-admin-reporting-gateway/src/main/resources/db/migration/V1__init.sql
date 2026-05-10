-- ─────────────────────────────────────────────────────────────────
-- VastuSetu — vs_reporting schema (V1__init.sql)
-- Owner: vs-admin-reporting-gateway
-- Generated: 2026-05-09
-- Total tables: 3
-- ─────────────────────────────────────────────────────────────────

USE vs_reporting;

-- ─────────────────────────────────────────────────────────────────
-- VSReportingMetricsTbl — daily snapshots for trend analysis
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSReportingMetricsTbl (
    id                          BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    snapshot_date               DATE          NOT NULL,
    metric_category             ENUM('REVENUE','USERS','LISTINGS','ENGAGEMENT','SUPPORT','PAYMENTS','ADS','RISK') NOT NULL,
    metric_name                 VARCHAR(150)  NOT NULL,
    dimension_key               VARCHAR(150)  NULL                COMMENT 'e.g. tier=PREMIUM, city=Mumbai',
    metric_value                DECIMAL(20,6) NOT NULL,
    metric_unit                 VARCHAR(20)   NULL,
    revenue_paise               BIGINT        NULL                COMMENT 'For revenue category',
    user_count                  BIGINT        NULL,
    listing_count               BIGINT        NULL,
    is_finalized                TINYINT(1)    NOT NULL DEFAULT 0  COMMENT 'TRUE once day-end batch confirms',
    notes                       VARCHAR(500)  NULL,
    created_at                  DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at                  DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by                  VARCHAR(64)   NULL,
    updated_by                  VARCHAR(64)   NULL,
    version                     BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    UNIQUE KEY uk_reporting_snapshot (snapshot_date, metric_name, dimension_key),
    INDEX idx_reporting_date (snapshot_date),
    INDEX idx_reporting_category (metric_category),
    INDEX idx_reporting_name_date (metric_name, snapshot_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSBuilderPerformanceTbl — builder-level metrics for rankings
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSBuilderPerformanceTbl (
    id                          BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    builder_id                  BINARY(16)    NOT NULL                COMMENT 'FK to vs_property.VSPropertyBuilderDetailsTbl',
    builder_name                VARCHAR(255)  NOT NULL,
    snapshot_date               DATE          NOT NULL,
    total_listings              INT           NOT NULL DEFAULT 0,
    active_listings             INT           NOT NULL DEFAULT 0,
    sold_listings               INT           NOT NULL DEFAULT 0,
    rented_listings             INT           NOT NULL DEFAULT 0,
    delisted_listings           INT           NOT NULL DEFAULT 0,
    avg_days_to_sell            DECIMAL(8,2)  NULL,
    avg_price_paise             BIGINT        NULL,
    median_price_paise          BIGINT        NULL,
    inquiry_count               INT           NOT NULL DEFAULT 0,
    view_count                  BIGINT        NOT NULL DEFAULT 0,
    favorite_count              INT           NOT NULL DEFAULT 0,
    complaint_count             INT           NOT NULL DEFAULT 0,
    litigation_count            INT           NOT NULL DEFAULT 0,
    avg_overall_stars           DECIMAL(3,2)  NULL,
    review_count                INT           NOT NULL DEFAULT 0,
    rera_compliance_pct         DECIMAL(5,2)  NULL,
    risk_score_avg              DECIMAL(5,2)  NULL,
    rank_overall                INT           NULL,
    rank_in_state               INT           NULL,
    rank_in_city                INT           NULL,
    created_at                  DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at                  DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by                  VARCHAR(64)   NULL,
    updated_by                  VARCHAR(64)   NULL,
    version                     BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    UNIQUE KEY uk_builder_perf_builder_date (builder_id, snapshot_date),
    INDEX idx_builder_perf_builder (builder_id),
    INDEX idx_builder_perf_date (snapshot_date),
    INDEX idx_builder_perf_rank (snapshot_date, rank_overall),
    INDEX idx_builder_perf_avg_stars (snapshot_date, avg_overall_stars)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSDataExportsTbl — audit log of data exports (PII redacted)
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSDataExportsTbl (
    id                      BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    requested_by_user_id    BINARY(16)    NOT NULL                COMMENT 'Admin / analyst user id',
    requested_by_email      VARCHAR(255)  NULL,
    export_type             ENUM('USER_LIST','PROPERTY_LIST','PAYMENT_LEDGER','REVENUE_REPORT','BUILDER_RANKINGS','SUPPORT_TICKETS','CUSTOM') NOT NULL,
    output_format           ENUM('CSV','JSON','XLSX','PARQUET') NOT NULL DEFAULT 'CSV',
    filters_json            JSON          NULL,
    column_set_json         JSON          NULL,
    row_count               BIGINT        NULL,
    pii_redacted            TINYINT(1)    NOT NULL DEFAULT 1,
    redacted_columns_json   JSON          NULL                COMMENT 'List of fields auto-redacted',
    status                  ENUM('REQUESTED','RUNNING','READY','EXPIRED','FAILED','PURGED') NOT NULL DEFAULT 'REQUESTED',
    output_s3_bucket        VARCHAR(150)  NULL,
    output_s3_key           VARCHAR(500)  NULL,
    file_size_bytes         BIGINT        NULL,
    download_url_expires_at DATETIME(6)   NULL,
    download_count          INT           NOT NULL DEFAULT 0,
    error_message           TEXT          NULL,
    started_at              DATETIME(6)   NULL,
    completed_at            DATETIME(6)   NULL,
    purged_at               DATETIME(6)   NULL,
    ip_address              VARCHAR(45)   NULL,
    created_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by              VARCHAR(64)   NULL,
    updated_by              VARCHAR(64)   NULL,
    version                 BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    INDEX idx_exports_user (requested_by_user_id),
    INDEX idx_exports_status (status),
    INDEX idx_exports_type (export_type),
    INDEX idx_exports_created (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
