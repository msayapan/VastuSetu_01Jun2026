-- ─────────────────────────────────────────────────────────────────
-- VastuSetu — vs_user schema (V1__init.sql)
-- Owner: vs-user-gateway
-- Generated: 2026-05-09
-- Total tables: 8
-- ─────────────────────────────────────────────────────────────────

USE vs_user;

-- ─────────────────────────────────────────────────────────────────
-- VSUsersTbl — primary user identity (email, phone, KYC status)
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSUsersTbl (
    id                BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    email_address     VARCHAR(255)  NOT NULL,
    phone_number      VARCHAR(20)   NOT NULL,
    password_hash     VARCHAR(255)  NULL                    COMMENT 'BCrypt hash; NULL for OTP-only buyers',
    full_name         VARCHAR(150)  NOT NULL,
    user_type         ENUM('BUYER','SELLER','AGENT','BUILDER','ADMIN') NOT NULL DEFAULT 'BUYER',
    kyc_status        ENUM('NOT_STARTED','PENDING','VERIFIED','REJECTED','EXPIRED') NOT NULL DEFAULT 'NOT_STARTED',
    account_status    ENUM('ACTIVE','SUSPENDED','BANNED','DEACTIVATED') NOT NULL DEFAULT 'ACTIVE',
    email_verified    TINYINT(1)    NOT NULL DEFAULT 0,
    phone_verified    TINYINT(1)    NOT NULL DEFAULT 0,
    last_login_at     DATETIME(6)   NULL,
    referral_code     VARCHAR(20)   NULL,
    referred_by_user_id BINARY(16)  NULL,
    created_at        DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at        DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by        VARCHAR(64)   NULL,
    updated_by        VARCHAR(64)   NULL,
    version           BIGINT        NOT NULL DEFAULT 0,
    deleted_at        DATETIME(6)   NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_users_email (email_address),
    UNIQUE KEY uk_users_phone (phone_number),
    UNIQUE KEY uk_users_referral_code (referral_code),
    INDEX idx_users_user_type (user_type),
    INDEX idx_users_kyc_status (kyc_status),
    INDEX idx_users_account_status (account_status),
    INDEX idx_users_referred_by (referred_by_user_id),
    INDEX idx_users_deleted_at (deleted_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSUserProfilesTbl — profile details, avatar, bio
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSUserProfilesTbl (
    id                BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    user_id           BINARY(16)    NOT NULL,
    avatar_url        VARCHAR(500)  NULL,
    bio               TEXT          NULL,
    date_of_birth     DATE          NULL,
    gender            ENUM('MALE','FEMALE','OTHER','PREFER_NOT_TO_SAY') NULL,
    occupation        VARCHAR(100)  NULL,
    address_line1     VARCHAR(255)  NULL,
    address_line2     VARCHAR(255)  NULL,
    city              VARCHAR(100)  NULL,
    state             VARCHAR(100)  NULL,
    postal_code       VARCHAR(20)   NULL,
    country           VARCHAR(100)  NOT NULL DEFAULT 'India',
    language_pref     VARCHAR(10)   NOT NULL DEFAULT 'en',
    created_at        DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at        DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by        VARCHAR(64)   NULL,
    updated_by        VARCHAR(64)   NULL,
    version           BIGINT        NOT NULL DEFAULT 0,
    deleted_at        DATETIME(6)   NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_profiles_user_id (user_id),
    INDEX idx_profiles_city (city),
    INDEX idx_profiles_state (state),
    INDEX idx_profiles_deleted_at (deleted_at),
    CONSTRAINT fk_profiles_user FOREIGN KEY (user_id) REFERENCES VSUsersTbl(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSUserSubscriptionsTbl — subscription tier, billing date, renewal
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSUserSubscriptionsTbl (
    id                  BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    user_id             BINARY(16)    NOT NULL,
    tier                ENUM('FREE','PREMIUM','PRO_AGENT','PRO_BUILDER') NOT NULL DEFAULT 'FREE',
    status              ENUM('ACTIVE','PAST_DUE','CANCELLED','EXPIRED','PAUSED') NOT NULL DEFAULT 'ACTIVE',
    billing_cycle       ENUM('MONTHLY','QUARTERLY','ANNUAL','LIFETIME') NOT NULL DEFAULT 'MONTHLY',
    started_at          DATETIME(6)   NOT NULL,
    current_period_start DATETIME(6)  NOT NULL,
    current_period_end   DATETIME(6)  NOT NULL,
    next_billing_at     DATETIME(6)   NULL,
    cancelled_at        DATETIME(6)   NULL,
    razorpay_subscription_id VARCHAR(64) NULL,
    amount_paise        BIGINT        NOT NULL DEFAULT 0      COMMENT 'Recurring amount in paise (INR/100)',
    currency            CHAR(3)       NOT NULL DEFAULT 'INR',
    auto_renew          TINYINT(1)    NOT NULL DEFAULT 1,
    created_at          DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at          DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by          VARCHAR(64)   NULL,
    updated_by          VARCHAR(64)   NULL,
    version             BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    UNIQUE KEY uk_subs_razorpay_id (razorpay_subscription_id),
    INDEX idx_subs_user_id (user_id),
    INDEX idx_subs_status (status),
    INDEX idx_subs_tier_status (tier, status),
    INDEX idx_subs_next_billing (next_billing_at),
    CONSTRAINT fk_subs_user FOREIGN KEY (user_id) REFERENCES VSUsersTbl(id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSUserDevicesTbl — registered devices, push tokens, last login
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSUserDevicesTbl (
    id              BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    user_id         BINARY(16)    NOT NULL,
    device_id       VARCHAR(128)  NOT NULL                  COMMENT 'iOS UUID or Android Advertising ID',
    device_type     ENUM('IOS','ANDROID','WEB','TABLET') NOT NULL,
    device_name     VARCHAR(150)  NULL,
    os_version      VARCHAR(50)   NULL,
    app_version     VARCHAR(50)   NULL,
    push_token      VARCHAR(512)  NULL                      COMMENT 'FCM/APNS token',
    push_provider   ENUM('FCM','APNS','WEB_PUSH') NULL,
    last_login_at   DATETIME(6)   NULL,
    last_ip_address VARCHAR(45)   NULL                      COMMENT 'IPv4/IPv6',
    is_active       TINYINT(1)    NOT NULL DEFAULT 1,
    is_trusted      TINYINT(1)    NOT NULL DEFAULT 0,
    created_at      DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at      DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by      VARCHAR(64)   NULL,
    updated_by      VARCHAR(64)   NULL,
    version         BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    UNIQUE KEY uk_devices_user_device (user_id, device_id),
    INDEX idx_devices_user_id (user_id),
    INDEX idx_devices_device_id (device_id),
    INDEX idx_devices_is_active (is_active),
    CONSTRAINT fk_devices_user FOREIGN KEY (user_id) REFERENCES VSUsersTbl(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSUserKYCDataTbl — KYC documents, verification status, expiry
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSUserKYCDataTbl (
    id                          BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    user_id                     BINARY(16)    NOT NULL,
    aadhaar_verified            TINYINT(1)    NOT NULL DEFAULT 0  COMMENT 'Aadhaar number never stored; only verified flag',
    aadhaar_last4               CHAR(4)       NULL                COMMENT 'Last 4 digits for display only',
    aadhaar_verified_at         DATETIME(6)   NULL,
    pan_number_encrypted        VARBINARY(512) NULL                COMMENT 'AES-256-GCM ciphertext; encrypt via AesGcmEncryptor',
    pan_verified                TINYINT(1)    NOT NULL DEFAULT 0,
    pan_verified_at             DATETIME(6)   NULL,
    gst_number_encrypted        VARBINARY(512) NULL                COMMENT 'AES-256-GCM ciphertext; encrypt via AesGcmEncryptor',
    gst_verified                TINYINT(1)    NOT NULL DEFAULT 0,
    bank_account_encrypted      VARBINARY(512) NULL                COMMENT 'AES-256-GCM ciphertext; encrypt via AesGcmEncryptor',
    bank_ifsc                   VARCHAR(20)   NULL,
    bank_verified               TINYINT(1)    NOT NULL DEFAULT 0,
    passport_number_encrypted   VARBINARY(512) NULL                COMMENT 'AES-256-GCM ciphertext; encrypt via AesGcmEncryptor',
    id_document_s3_key          VARCHAR(500)  NULL                COMMENT 'S3 key (server-side encrypted)',
    address_proof_s3_key        VARCHAR(500)  NULL,
    selfie_s3_key               VARCHAR(500)  NULL,
    overall_status              ENUM('NOT_STARTED','PENDING','VERIFIED','REJECTED','EXPIRED') NOT NULL DEFAULT 'NOT_STARTED',
    rejection_reason            VARCHAR(500)  NULL,
    expires_at                  DATETIME(6)   NULL,
    apisetu_request_id          VARCHAR(128)  NULL,
    created_at                  DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at                  DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by                  VARCHAR(64)   NULL,
    updated_by                  VARCHAR(64)   NULL,
    version                     BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    UNIQUE KEY uk_kyc_user_id (user_id),
    INDEX idx_kyc_overall_status (overall_status),
    INDEX idx_kyc_expires_at (expires_at),
    CONSTRAINT fk_kyc_user FOREIGN KEY (user_id) REFERENCES VSUsersTbl(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSUserPreferencesTbl — saved searches, alerts, notifications
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSUserPreferencesTbl (
    id                      BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    user_id                 BINARY(16)    NOT NULL,
    saved_searches          JSON          NULL                COMMENT 'Array of saved filter sets',
    saved_property_ids      JSON          NULL                COMMENT 'Array of UUID strings for wishlisted properties',
    alert_email_enabled     TINYINT(1)    NOT NULL DEFAULT 1,
    alert_push_enabled      TINYINT(1)    NOT NULL DEFAULT 1,
    alert_sms_enabled       TINYINT(1)    NOT NULL DEFAULT 0,
    alert_frequency         ENUM('IMMEDIATE','DAILY','WEEKLY','OFF') NOT NULL DEFAULT 'DAILY',
    marketing_opt_in        TINYINT(1)    NOT NULL DEFAULT 0,
    preferred_cities        JSON          NULL,
    price_min_paise         BIGINT        NULL,
    price_max_paise         BIGINT        NULL,
    bedrooms_min            INT           NULL,
    property_types          JSON          NULL                COMMENT 'Array: APARTMENT, VILLA, PLOT, etc.',
    created_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by              VARCHAR(64)   NULL,
    updated_by              VARCHAR(64)   NULL,
    version                 BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    UNIQUE KEY uk_prefs_user_id (user_id),
    CONSTRAINT fk_prefs_user FOREIGN KEY (user_id) REFERENCES VSUsersTbl(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSUserFollowingTbl — users following other users (builders/agents)
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSUserFollowingTbl (
    id                  BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    follower_user_id    BINARY(16)    NOT NULL,
    followee_user_id    BINARY(16)    NOT NULL,
    notify_on_new_listing TINYINT(1)  NOT NULL DEFAULT 1,
    created_at          DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at          DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by          VARCHAR(64)   NULL,
    updated_by          VARCHAR(64)   NULL,
    version             BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    UNIQUE KEY uk_following_pair (follower_user_id, followee_user_id),
    INDEX idx_following_follower (follower_user_id),
    INDEX idx_following_followee (followee_user_id),
    CONSTRAINT fk_following_follower FOREIGN KEY (follower_user_id) REFERENCES VSUsersTbl(id) ON DELETE CASCADE,
    CONSTRAINT fk_following_followee FOREIGN KEY (followee_user_id) REFERENCES VSUsersTbl(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSContactListTbl — user's contact list (for referrals)
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSContactListTbl (
    id                  BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    user_id             BINARY(16)    NOT NULL,
    contact_name        VARCHAR(150)  NOT NULL,
    contact_phone       VARCHAR(20)   NULL,
    contact_email       VARCHAR(255)  NULL,
    matched_user_id     BINARY(16)    NULL                  COMMENT 'NULL if contact is not yet a VastuSetu user',
    referral_sent_at    DATETIME(6)   NULL,
    referral_accepted_at DATETIME(6)  NULL,
    created_at          DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at          DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by          VARCHAR(64)   NULL,
    updated_by          VARCHAR(64)   NULL,
    version             BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    INDEX idx_contacts_user_id (user_id),
    INDEX idx_contacts_phone (contact_phone),
    INDEX idx_contacts_matched (matched_user_id),
    CONSTRAINT fk_contacts_user FOREIGN KEY (user_id) REFERENCES VSUsersTbl(id) ON DELETE CASCADE,
    CONSTRAINT fk_contacts_matched FOREIGN KEY (matched_user_id) REFERENCES VSUsersTbl(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
