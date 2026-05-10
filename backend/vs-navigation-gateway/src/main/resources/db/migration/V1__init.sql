-- ─────────────────────────────────────────────────────────────────
-- VastuSetu — vs_navigation schema (V1__init.sql)
-- Owner: vs-navigation-gateway
-- Generated: 2026-05-09
-- Total tables: 3
-- ─────────────────────────────────────────────────────────────────

USE vs_navigation;

-- ─────────────────────────────────────────────────────────────────
-- VSNavigationDetailsTbl — proximity data per property (6 categories)
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSNavigationDetailsTbl (
    id                      BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    property_id             BINARY(16)    NOT NULL                COMMENT 'FK to vs_property (no cross-schema FK)',
    latitude                DECIMAL(10,7) NOT NULL,
    longitude               DECIMAL(10,7) NOT NULL,
    schools_json            JSON          NULL                    COMMENT 'Top 3 nearest schools',
    hospitals_json          JSON          NULL                    COMMENT 'Top 3 nearest hospitals',
    shopping_json           JSON          NULL                    COMMENT 'Malls / market centers',
    transport_json          JSON          NULL                    COMMENT 'Metro / bus / railway',
    offices_json            JSON          NULL                    COMMENT 'IT parks / business districts',
    entertainment_json      JSON          NULL                    COMMENT 'Restaurants / multiplexes / parks',
    walkability_score       INT           NULL                    COMMENT '0-100 walk score',
    transit_score           INT           NULL,
    safety_score            INT           NULL,
    last_refreshed_at       DATETIME(6)   NULL,
    next_refresh_at         DATETIME(6)   NULL,
    google_api_call_count   INT           NOT NULL DEFAULT 0,
    created_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by              VARCHAR(64)   NULL,
    updated_by              VARCHAR(64)   NULL,
    version                 BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    UNIQUE KEY uk_nav_property (property_id),
    INDEX idx_nav_geo (latitude, longitude),
    INDEX idx_nav_next_refresh (next_refresh_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSUserFavoritePlacesTbl — saved work / home / commute anchors
-- Address fields encrypted per DPDP guidelines.
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSUserFavoritePlacesTbl (
    id                      BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    user_id                 BINARY(16)    NOT NULL,
    place_label             VARCHAR(100)  NOT NULL                COMMENT 'e.g. Home, Office, School',
    place_type              ENUM('HOME','OFFICE','SCHOOL','GYM','OTHER') NOT NULL DEFAULT 'OTHER',
    address_encrypted       VARBINARY(512) NULL                   COMMENT 'AES-256-GCM ciphertext; encrypt via AesGcmEncryptor',
    latitude                DECIMAL(10,7) NULL,
    longitude               DECIMAL(10,7) NULL,
    google_place_id         VARCHAR(255)  NULL,
    preferred_transport     ENUM('DRIVING','TRANSIT','WALKING','BICYCLING') NOT NULL DEFAULT 'DRIVING',
    arrival_time_local      TIME          NULL                    COMMENT 'Used for commute time alerts',
    is_default              TINYINT(1)    NOT NULL DEFAULT 0,
    created_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by              VARCHAR(64)   NULL,
    updated_by              VARCHAR(64)   NULL,
    version                 BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    INDEX idx_fav_user (user_id),
    INDEX idx_fav_user_type (user_id, place_type),
    INDEX idx_fav_geo (latitude, longitude)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSAmenityCacheTbl — global amenity directory (refreshed monthly)
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSAmenityCacheTbl (
    id                      BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    google_place_id         VARCHAR(255)  NOT NULL,
    name                    VARCHAR(255)  NOT NULL,
    category                ENUM('SCHOOL','HOSPITAL','SHOPPING','TRANSPORT','OFFICE','ENTERTAINMENT','OTHER') NOT NULL,
    sub_category            VARCHAR(100)  NULL                    COMMENT 'e.g. PRIMARY_SCHOOL, METRO_STATION',
    address                 VARCHAR(500)  NULL,
    city                    VARCHAR(100)  NULL,
    state                   VARCHAR(100)  NULL,
    latitude                DECIMAL(10,7) NOT NULL,
    longitude               DECIMAL(10,7) NOT NULL,
    rating                  DECIMAL(3,2)  NULL                    COMMENT 'Google rating 0.0-5.0',
    user_ratings_total      INT           NULL,
    phone                   VARCHAR(30)   NULL,
    website_url             VARCHAR(500)  NULL,
    opening_hours_json      JSON          NULL,
    metadata_json           JSON          NULL,
    last_refreshed_at       DATETIME(6)   NOT NULL,
    next_refresh_at         DATETIME(6)   NULL,
    is_active               TINYINT(1)    NOT NULL DEFAULT 1,
    created_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by              VARCHAR(64)   NULL,
    updated_by              VARCHAR(64)   NULL,
    version                 BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    UNIQUE KEY uk_amenity_place_id (google_place_id),
    INDEX idx_amenity_cat (category),
    INDEX idx_amenity_city_cat (city, category),
    INDEX idx_amenity_geo (latitude, longitude),
    INDEX idx_amenity_next_refresh (next_refresh_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
