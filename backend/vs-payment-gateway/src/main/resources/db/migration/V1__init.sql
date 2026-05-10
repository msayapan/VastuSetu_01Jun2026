-- ─────────────────────────────────────────────────────────────────
-- VastuSetu — vs_payment schema (V1__init.sql)
-- Owner: vs-payment-gateway
-- Generated: 2026-05-09
-- Total tables: 4
-- ─────────────────────────────────────────────────────────────────

USE vs_payment;

-- ─────────────────────────────────────────────────────────────────
-- VSPaymentsTbl — Razorpay orders, payments, status, webhooks
-- idempotency_key UNIQUE — prevents duplicate webhook processing.
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSPaymentsTbl (
    id                          BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    user_id                     BINARY(16)    NOT NULL                COMMENT 'FK to vs_user (no cross-schema FK)',
    order_id                    VARCHAR(64)   NOT NULL                COMMENT 'Internal order ID (UUID-like)',
    razorpay_order_id           VARCHAR(64)   NULL                    COMMENT 'order_xxxxx from Razorpay',
    razorpay_payment_id         VARCHAR(64)   NULL                    COMMENT 'pay_xxxxx from Razorpay',
    razorpay_signature          VARCHAR(255)  NULL                    COMMENT 'HMAC for webhook verification',
    idempotency_key             VARCHAR(128)  NOT NULL                COMMENT 'Client-supplied or webhook event id; UNIQUE',
    payment_purpose             ENUM('SUBSCRIPTION','AD_CREDIT','PREMIUM_LISTING','ONE_TIME','REFUND_OFFSET','OTHER') NOT NULL,
    related_entity_id           BINARY(16)    NULL                    COMMENT 'Subscription / campaign / listing id',
    amount_paise                BIGINT        NOT NULL                COMMENT 'Total charged in paise',
    tax_paise                   BIGINT        NOT NULL DEFAULT 0      COMMENT 'GST 18% if applicable',
    currency                    CHAR(3)       NOT NULL DEFAULT 'INR',
    method                      ENUM('CARD','UPI','NETBANKING','WALLET','EMI','PAYLATER','UNKNOWN') NULL,
    status                      ENUM('CREATED','ATTEMPTED','AUTHORIZED','CAPTURED','FAILED','REFUNDED','PARTIALLY_REFUNDED','CANCELLED') NOT NULL DEFAULT 'CREATED',
    failure_code                VARCHAR(64)   NULL,
    failure_description         VARCHAR(500)  NULL,
    captured_at                 DATETIME(6)   NULL,
    webhook_received_at         DATETIME(6)   NULL,
    webhook_event_count         INT           NOT NULL DEFAULT 0,
    raw_webhook_payload         JSON          NULL,
    invoice_id                  BINARY(16)    NULL,
    notes                       VARCHAR(500)  NULL,
    created_at                  DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at                  DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by                  VARCHAR(64)   NULL,
    updated_by                  VARCHAR(64)   NULL,
    version                     BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    UNIQUE KEY uk_payments_order_id (order_id),
    UNIQUE KEY uk_payments_idempotency (idempotency_key),
    UNIQUE KEY uk_payments_razorpay_order (razorpay_order_id),
    UNIQUE KEY uk_payments_razorpay_payment (razorpay_payment_id),
    INDEX idx_payments_user (user_id),
    INDEX idx_payments_status (status),
    INDEX idx_payments_purpose (payment_purpose),
    INDEX idx_payments_user_status (user_id, status, created_at),
    INDEX idx_payments_captured_at (captured_at),
    INDEX idx_payments_invoice (invoice_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSInvoicesTbl — invoice records, GST, totals, delivery
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSInvoicesTbl (
    id                      BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    invoice_number          VARCHAR(40)   NOT NULL              COMMENT 'e.g. VS/2026/05/000123',
    user_id                 BINARY(16)    NOT NULL,
    payment_id              BINARY(16)    NULL,
    billing_name            VARCHAR(255)  NOT NULL,
    billing_email           VARCHAR(255)  NULL,
    billing_address         VARCHAR(500)  NULL,
    billing_gstin           VARCHAR(20)   NULL,
    billing_state_code      VARCHAR(5)    NULL,
    line_items_json         JSON          NOT NULL              COMMENT 'Array of {description, qty, unit_paise, total_paise}',
    subtotal_paise          BIGINT        NOT NULL,
    tax_rate_pct            DECIMAL(5,2)  NOT NULL DEFAULT 18.00,
    cgst_paise              BIGINT        NOT NULL DEFAULT 0,
    sgst_paise              BIGINT        NOT NULL DEFAULT 0,
    igst_paise              BIGINT        NOT NULL DEFAULT 0,
    discount_paise          BIGINT        NOT NULL DEFAULT 0,
    total_paise             BIGINT        NOT NULL,
    currency                CHAR(3)       NOT NULL DEFAULT 'INR',
    status                  ENUM('DRAFT','ISSUED','PAID','PARTIALLY_PAID','OVERDUE','CANCELLED','REFUNDED') NOT NULL DEFAULT 'DRAFT',
    issued_at               DATETIME(6)   NULL,
    due_at                  DATETIME(6)   NULL,
    paid_at                 DATETIME(6)   NULL,
    sent_email_at           DATETIME(6)   NULL,
    pdf_s3_key              VARCHAR(500)  NULL,
    created_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by              VARCHAR(64)   NULL,
    updated_by              VARCHAR(64)   NULL,
    version                 BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    UNIQUE KEY uk_invoices_number (invoice_number),
    INDEX idx_invoices_user (user_id),
    INDEX idx_invoices_payment (payment_id),
    INDEX idx_invoices_status (status),
    INDEX idx_invoices_issued_at (issued_at),
    CONSTRAINT fk_invoices_payment FOREIGN KEY (payment_id) REFERENCES VSPaymentsTbl(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Add the FK from payments → invoices once invoices exists
ALTER TABLE VSPaymentsTbl
    ADD CONSTRAINT fk_payments_invoice FOREIGN KEY (invoice_id)
        REFERENCES VSInvoicesTbl(id) ON DELETE SET NULL;

-- ─────────────────────────────────────────────────────────────────
-- VSRefundsTbl — refund requests and processing
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSRefundsTbl (
    id                      BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    payment_id              BINARY(16)    NOT NULL,
    user_id                 BINARY(16)    NOT NULL,
    razorpay_refund_id      VARCHAR(64)   NULL                  COMMENT 'rfnd_xxxxx',
    idempotency_key         VARCHAR(128)  NOT NULL,
    amount_paise            BIGINT        NOT NULL,
    currency                CHAR(3)       NOT NULL DEFAULT 'INR',
    reason                  ENUM('CUSTOMER_REQUEST','DUPLICATE_PAYMENT','FRAUD','SERVICE_NOT_DELIVERED','ADMIN_OVERRIDE','OTHER') NOT NULL,
    reason_notes            VARCHAR(1000) NULL,
    status                  ENUM('REQUESTED','APPROVED','PROCESSING','COMPLETED','FAILED','REJECTED') NOT NULL DEFAULT 'REQUESTED',
    requested_by            VARCHAR(64)   NOT NULL              COMMENT 'User ID or admin ID',
    approved_by             VARCHAR(64)   NULL,
    approved_at             DATETIME(6)   NULL,
    processed_at            DATETIME(6)   NULL,
    failure_code            VARCHAR(64)   NULL,
    failure_description     VARCHAR(500)  NULL,
    raw_response_json       JSON          NULL,
    created_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by              VARCHAR(64)   NULL,
    updated_by              VARCHAR(64)   NULL,
    version                 BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    UNIQUE KEY uk_refunds_idempotency (idempotency_key),
    UNIQUE KEY uk_refunds_razorpay (razorpay_refund_id),
    INDEX idx_refunds_payment (payment_id),
    INDEX idx_refunds_user (user_id),
    INDEX idx_refunds_status (status),
    CONSTRAINT fk_refunds_payment FOREIGN KEY (payment_id) REFERENCES VSPaymentsTbl(id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSPaymentReconciliationLogTbl — nightly reconciliation results
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSPaymentReconciliationLogTbl (
    id                          BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    run_date                    DATE          NOT NULL,
    run_started_at              DATETIME(6)   NOT NULL,
    run_completed_at            DATETIME(6)   NULL,
    status                      ENUM('RUNNING','COMPLETED','FAILED','PARTIAL','HALTED') NOT NULL DEFAULT 'RUNNING',
    razorpay_payment_count      INT           NOT NULL DEFAULT 0,
    local_payment_count         INT           NOT NULL DEFAULT 0,
    matched_count               INT           NOT NULL DEFAULT 0,
    missing_in_local_count      INT           NOT NULL DEFAULT 0  COMMENT 'In Razorpay, not in VSPaymentsTbl',
    missing_in_razorpay_count   INT           NOT NULL DEFAULT 0  COMMENT 'In VSPaymentsTbl, not in Razorpay',
    discrepancy_amount_paise    BIGINT        NOT NULL DEFAULT 0,
    discrepancy_pct             DECIMAL(7,4)  NULL,
    alert_raised                TINYINT(1)    NOT NULL DEFAULT 0,
    discrepancies_json          JSON          NULL                COMMENT 'Detailed list of unmatched payments',
    error_message               TEXT          NULL,
    triggered_by                ENUM('CRON','MANUAL','RETRY') NOT NULL DEFAULT 'CRON',
    created_at                  DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at                  DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by                  VARCHAR(64)   NULL,
    updated_by                  VARCHAR(64)   NULL,
    version                     BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    UNIQUE KEY uk_recon_run_date (run_date, run_started_at),
    INDEX idx_recon_run_date (run_date),
    INDEX idx_recon_status (status),
    INDEX idx_recon_alert (alert_raised)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
