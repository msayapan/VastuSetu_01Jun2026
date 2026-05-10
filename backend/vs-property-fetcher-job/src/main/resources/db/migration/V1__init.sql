-- ─────────────────────────────────────────────────────────────────
-- VastuSetu — vs_property schema (V1__init.sql)
-- Owner: vs-property-gateway + vs-property-fetcher-job
-- Generated: 2026-05-09
-- Total tables: 8
-- ─────────────────────────────────────────────────────────────────

USE vs_property;

-- ─────────────────────────────────────────────────────────────────
-- VSPropertySearchDataTbl — core property record (search hot path)
-- FULLTEXT index on (title, description); composite index on (city,
-- price_paise, bedrooms_count, status, deleted_at) for faceted search.
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSPropertySearchDataTbl (
    id                      BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    listing_code            VARCHAR(32)   NOT NULL                COMMENT 'Public-facing short ID e.g. VS-MH-12345',
    seller_user_id          BINARY(16)    NOT NULL                COMMENT 'FK to vs_user.VSUsersTbl (no cross-schema FK)',
    builder_id              BINARY(16)    NULL,
    title                   VARCHAR(255)  NOT NULL,
    description             TEXT          NULL,
    property_type           ENUM('APARTMENT','VILLA','INDEPENDENT_HOUSE','PLOT','COMMERCIAL','OFFICE','SHOP','WAREHOUSE','PG','LAND') NOT NULL,
    listing_type            ENUM('SALE','RENT','LEASE','PG') NOT NULL DEFAULT 'SALE',
    status                  ENUM('DRAFT','PENDING_VERIFICATION','ACTIVE','UNDER_REVIEW','SOLD','RENTED','EXPIRED','DELISTED','REJECTED') NOT NULL DEFAULT 'DRAFT',
    price_paise             BIGINT        NOT NULL                COMMENT 'Total price or monthly rent in paise',
    price_negotiable        TINYINT(1)    NOT NULL DEFAULT 0,
    maintenance_paise       BIGINT        NULL,
    deposit_paise           BIGINT        NULL                    COMMENT 'For rent listings',
    area_sqft               DECIMAL(10,2) NULL,
    carpet_area_sqft        DECIMAL(10,2) NULL,
    built_up_area_sqft      DECIMAL(10,2) NULL,
    bedrooms_count          INT           NULL,
    bathrooms_count         INT           NULL,
    balconies_count         INT           NULL,
    parking_count           INT           NULL,
    floor_number            INT           NULL,
    total_floors            INT           NULL,
    furnishing              ENUM('UNFURNISHED','SEMI_FURNISHED','FULLY_FURNISHED') NULL,
    age_of_property_years   INT           NULL,
    facing                  ENUM('NORTH','SOUTH','EAST','WEST','NORTH_EAST','NORTH_WEST','SOUTH_EAST','SOUTH_WEST') NULL,
    address_line1           VARCHAR(255)  NOT NULL,
    address_line2           VARCHAR(255)  NULL,
    locality                VARCHAR(150)  NULL,
    city                    VARCHAR(100)  NOT NULL,
    state                   VARCHAR(100)  NOT NULL,
    state_code              VARCHAR(5)    NULL                    COMMENT 'e.g. MH, KA — joins to vs_shared.VSReraStatesTbl',
    postal_code             VARCHAR(20)   NULL,
    country                 VARCHAR(100)  NOT NULL DEFAULT 'India',
    latitude                DECIMAL(10,7) NULL,
    longitude               DECIMAL(10,7) NULL,
    rera_registration_no    VARCHAR(64)   NULL,
    rera_status             ENUM('REGISTERED','PENDING','EXEMPT','NOT_FOUND','EXPIRED','UNDER_DISPUTE') NULL,
    risk_score              INT           NULL                    COMMENT 'Composite property risk 0-100',
    view_count              BIGINT        NOT NULL DEFAULT 0,
    inquiry_count           INT           NOT NULL DEFAULT 0,
    favorite_count          INT           NOT NULL DEFAULT 0,
    source                  ENUM('MANUAL','SCRAPED_99ACRES','SCRAPED_MAGICBRICKS','BULK_IMPORT','BUILDER_FEED') NOT NULL DEFAULT 'MANUAL',
    source_url              VARCHAR(1000) NULL,
    published_at            DATETIME(6)   NULL,
    expires_at              DATETIME(6)   NULL,
    created_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by              VARCHAR(64)   NULL,
    updated_by              VARCHAR(64)   NULL,
    version                 BIGINT        NOT NULL DEFAULT 0,
    deleted_at              DATETIME(6)   NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_property_listing_code (listing_code),
    UNIQUE KEY uk_property_rera_no (rera_registration_no),
    INDEX idx_property_seller (seller_user_id),
    INDEX idx_property_builder (builder_id),
    INDEX idx_property_status (status),
    INDEX idx_property_city (city),
    INDEX idx_property_locality (locality),
    INDEX idx_property_state_code (state_code),
    INDEX idx_property_geo (latitude, longitude),
    INDEX idx_property_deleted_at (deleted_at),
    -- Hot-path composite for faceted search
    INDEX idx_property_search_facet (city, price_paise, bedrooms_count, status, deleted_at),
    INDEX idx_property_type_status (property_type, status, listing_type),
    INDEX idx_property_published (published_at),
    FULLTEXT INDEX ftx_property_text (title, description)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSPropertyBuilderDetailsTbl — builder profiles, license, history
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSPropertyBuilderDetailsTbl (
    id                      BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    builder_name            VARCHAR(255)  NOT NULL,
    legal_entity_name       VARCHAR(255)  NULL,
    cin_number              VARCHAR(64)   NULL                    COMMENT 'Corporate Identification Number',
    gstin_encrypted         VARBINARY(512) NULL                   COMMENT 'AES-256-GCM ciphertext; encrypt via AesGcmEncryptor',
    rera_promoter_id        VARCHAR(64)   NULL,
    incorporation_year      INT           NULL,
    headquarters_city       VARCHAR(100)  NULL,
    headquarters_state      VARCHAR(100)  NULL,
    website_url             VARCHAR(500)  NULL,
    contact_email           VARCHAR(255)  NULL,
    contact_phone           VARCHAR(20)   NULL,
    total_projects          INT           NOT NULL DEFAULT 0,
    completed_projects      INT           NOT NULL DEFAULT 0,
    ongoing_projects        INT           NOT NULL DEFAULT 0,
    avg_delivery_delay_days INT           NULL,
    complaint_count         INT           NOT NULL DEFAULT 0,
    litigation_count        INT           NOT NULL DEFAULT 0,
    bio                     TEXT          NULL,
    logo_url                VARCHAR(500)  NULL,
    is_verified             TINYINT(1)    NOT NULL DEFAULT 0,
    verification_source     VARCHAR(100)  NULL,
    created_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by              VARCHAR(64)   NULL,
    updated_by              VARCHAR(64)   NULL,
    version                 BIGINT        NOT NULL DEFAULT 0,
    deleted_at              DATETIME(6)   NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_builder_cin (cin_number),
    UNIQUE KEY uk_builder_rera_promoter (rera_promoter_id),
    INDEX idx_builder_name (builder_name),
    INDEX idx_builder_state (headquarters_state),
    INDEX idx_builder_verified (is_verified),
    INDEX idx_builder_deleted_at (deleted_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSPropertyRiskDetailsTbl — title issues, litigations, encumbrances
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSPropertyRiskDetailsTbl (
    id                          BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    property_id                 BINARY(16)    NOT NULL,
    title_clear                 TINYINT(1)    NULL,
    title_issue_description     TEXT          NULL,
    encumbrance_exists          TINYINT(1)    NOT NULL DEFAULT 0,
    encumbrance_details         TEXT          NULL,
    litigation_exists           TINYINT(1)    NOT NULL DEFAULT 0,
    litigation_details          TEXT          NULL,
    pending_dues_exist          TINYINT(1)    NOT NULL DEFAULT 0,
    pending_dues_amount_paise   BIGINT        NULL,
    igr_verification_status     ENUM('NOT_REQUESTED','PENDING','VERIFIED','FAILED','MANUAL_REVIEW') NOT NULL DEFAULT 'NOT_REQUESTED',
    igr_verified_at             DATETIME(6)   NULL,
    igr_request_id              VARCHAR(128)  NULL,
    overall_risk_band           ENUM('LOW','MEDIUM','HIGH','CRITICAL') NULL,
    risk_score                  INT           NULL                COMMENT '0-100 composite',
    last_assessed_at            DATETIME(6)   NULL,
    created_at                  DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at                  DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by                  VARCHAR(64)   NULL,
    updated_by                  VARCHAR(64)   NULL,
    version                     BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    UNIQUE KEY uk_risk_property (property_id),
    INDEX idx_risk_band (overall_risk_band),
    INDEX idx_risk_igr_status (igr_verification_status),
    CONSTRAINT fk_risk_property FOREIGN KEY (property_id) REFERENCES VSPropertySearchDataTbl(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSPropertyDocumentsTbl — photos, videos, 3D tours, legal docs
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSPropertyDocumentsTbl (
    id              BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    property_id     BINARY(16)    NOT NULL,
    document_type   ENUM('PHOTO','VIDEO','FLOOR_PLAN','3D_TOUR','BROCHURE','RERA_CERT','TITLE_DEED','SALE_AGREEMENT','TAX_RECEIPT','NOC','OTHER') NOT NULL,
    s3_bucket       VARCHAR(150)  NOT NULL,
    s3_key          VARCHAR(500)  NOT NULL,
    public_url      VARCHAR(1000) NULL,
    mime_type       VARCHAR(100)  NULL,
    file_size_bytes BIGINT        NULL,
    width_px        INT           NULL,
    height_px       INT           NULL,
    duration_seconds INT          NULL                            COMMENT 'For videos / 3D tours',
    caption         VARCHAR(500)  NULL,
    display_order   INT           NOT NULL DEFAULT 0,
    is_primary      TINYINT(1)    NOT NULL DEFAULT 0,
    is_public       TINYINT(1)    NOT NULL DEFAULT 1,
    uploaded_by     BINARY(16)    NULL,
    created_at      DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at      DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by      VARCHAR(64)   NULL,
    updated_by      VARCHAR(64)   NULL,
    version         BIGINT        NOT NULL DEFAULT 0,
    deleted_at      DATETIME(6)   NULL,
    PRIMARY KEY (id),
    INDEX idx_docs_property (property_id),
    INDEX idx_docs_type (document_type),
    INDEX idx_docs_property_order (property_id, display_order),
    INDEX idx_docs_deleted_at (deleted_at),
    CONSTRAINT fk_docs_property FOREIGN KEY (property_id) REFERENCES VSPropertySearchDataTbl(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSPropertyAmenitiesTbl — features and nearby amenity highlights
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSPropertyAmenitiesTbl (
    id              BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    property_id     BINARY(16)    NOT NULL,
    amenity_code    VARCHAR(64)   NOT NULL                COMMENT 'e.g. SWIMMING_POOL, GYM, LIFT, CCTV, POWER_BACKUP',
    amenity_name    VARCHAR(150)  NOT NULL,
    category        ENUM('IN_UNIT','IN_BUILDING','NEARBY','SAFETY','RECREATION','UTILITY','OTHER') NOT NULL,
    distance_meters INT           NULL                    COMMENT 'For NEARBY category',
    notes           VARCHAR(500)  NULL,
    created_at      DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at      DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by      VARCHAR(64)   NULL,
    updated_by      VARCHAR(64)   NULL,
    version         BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    UNIQUE KEY uk_amenity_property_code (property_id, amenity_code),
    INDEX idx_amenity_property (property_id),
    INDEX idx_amenity_code (amenity_code),
    INDEX idx_amenity_category (category),
    CONSTRAINT fk_amenity_property FOREIGN KEY (property_id) REFERENCES VSPropertySearchDataTbl(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSPropertyHistoryTbl — price history, status changes, ownership
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSPropertyHistoryTbl (
    id              BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    property_id     BINARY(16)    NOT NULL,
    change_type     ENUM('PRICE','STATUS','OWNER','LISTING_UPDATE','RERA_STATUS','RISK_SCORE') NOT NULL,
    old_value       VARCHAR(500)  NULL,
    new_value       VARCHAR(500)  NULL,
    old_price_paise BIGINT        NULL,
    new_price_paise BIGINT        NULL,
    changed_by      VARCHAR(64)   NULL                    COMMENT 'User ID, system ID, or admin ID',
    change_reason   VARCHAR(500)  NULL,
    effective_at    DATETIME(6)   NOT NULL,
    created_at      DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at      DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by      VARCHAR(64)   NULL,
    updated_by      VARCHAR(64)   NULL,
    version         BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    INDEX idx_history_property (property_id),
    INDEX idx_history_type (change_type),
    INDEX idx_history_property_effective (property_id, effective_at),
    CONSTRAINT fk_history_property FOREIGN KEY (property_id) REFERENCES VSPropertySearchDataTbl(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSRERAValidationStatusTbl — RERA registration tracking & polling
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSRERAValidationStatusTbl (
    id                          BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    property_id                 BINARY(16)    NOT NULL,
    rera_registration_no        VARCHAR(64)   NULL,
    state_code                  VARCHAR(5)    NULL                COMMENT 'Joins to vs_shared.VSReraStatesTbl',
    rera_authority_name         VARCHAR(255)  NULL,
    project_name                VARCHAR(255)  NULL,
    promoter_name               VARCHAR(255)  NULL,
    registration_date           DATE          NULL,
    expiry_date                 DATE          NULL,
    status                      ENUM('REGISTERED','PENDING','EXEMPT','NOT_FOUND','EXPIRED','UNDER_DISPUTE','REVOKED') NOT NULL DEFAULT 'PENDING',
    api_provider                ENUM('SUREPASS','MANUAL_SCRAPE','PORTAL_LOOKUP','MANUAL_ENTRY') NULL,
    last_polled_at              DATETIME(6)   NULL,
    next_poll_at                DATETIME(6)   NULL,
    raw_response_json           JSON          NULL,
    compliance_notes            TEXT          NULL,
    created_at                  DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at                  DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by                  VARCHAR(64)   NULL,
    updated_by                  VARCHAR(64)   NULL,
    version                     BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    UNIQUE KEY uk_rera_property (property_id),
    INDEX idx_rera_registration_no (rera_registration_no),
    INDEX idx_rera_status (status),
    INDEX idx_rera_state_code (state_code),
    INDEX idx_rera_next_poll (next_poll_at),
    CONSTRAINT fk_rera_property FOREIGN KEY (property_id) REFERENCES VSPropertySearchDataTbl(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSPropertyDuplicateTbl — merged/duplicate property tracking
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSPropertyDuplicateTbl (
    id                  BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    canonical_property_id BINARY(16)  NOT NULL                COMMENT 'The surviving property after merge',
    duplicate_property_id BINARY(16)  NOT NULL                COMMENT 'The property absorbed/flagged',
    similarity_score    DECIMAL(5,4)  NULL                    COMMENT '0.0 – 1.0',
    match_reason        ENUM('ADDRESS_GEO_50M','BUILDER_PROJECT','RERA_NUMBER','MANUAL_FLAG','TITLE_HASH') NOT NULL,
    distance_meters     INT           NULL,
    resolution          ENUM('PENDING','MERGED','SEPARATE','MANUAL_REVIEW') NOT NULL DEFAULT 'PENDING',
    resolved_by         VARCHAR(64)   NULL,
    resolved_at         DATETIME(6)   NULL,
    notes               TEXT          NULL,
    created_at          DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at          DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by          VARCHAR(64)   NULL,
    updated_by          VARCHAR(64)   NULL,
    version             BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    UNIQUE KEY uk_dup_pair (canonical_property_id, duplicate_property_id),
    INDEX idx_dup_canonical (canonical_property_id),
    INDEX idx_dup_duplicate (duplicate_property_id),
    INDEX idx_dup_resolution (resolution),
    CONSTRAINT fk_dup_canonical FOREIGN KEY (canonical_property_id) REFERENCES VSPropertySearchDataTbl(id) ON DELETE CASCADE,
    CONSTRAINT fk_dup_duplicate FOREIGN KEY (duplicate_property_id) REFERENCES VSPropertySearchDataTbl(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
