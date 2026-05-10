-- ─────────────────────────────────────────────────────────────────
-- VastuSetu — vs_customer schema (V1__init.sql)
-- Owner: vs-customer-service-gateway
-- Generated: 2026-05-09
-- Total tables: 4
-- ─────────────────────────────────────────────────────────────────

USE vs_customer;

-- ─────────────────────────────────────────────────────────────────
-- VSChatConversationsTbl — chatbot + agent conversations
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSChatConversationsTbl (
    id                      BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    user_id                 BINARY(16)    NOT NULL                COMMENT 'FK to vs_user (no cross-schema FK)',
    channel                 ENUM('WEB','IOS','ANDROID','EMAIL','WHATSAPP') NOT NULL DEFAULT 'WEB',
    initial_intent          VARCHAR(100)  NULL                    COMMENT 'NLP-classified intent',
    intent_confidence       DECIMAL(5,4)  NULL                    COMMENT '0.0 – 1.0',
    sentiment               ENUM('POSITIVE','NEUTRAL','NEGATIVE','MIXED') NULL,
    sentiment_score         DECIMAL(4,3)  NULL                    COMMENT '-1.0 to +1.0',
    bot_handled_only        TINYINT(1)    NOT NULL DEFAULT 1,
    escalated_at            DATETIME(6)   NULL,
    escalated_to_agent_id   BINARY(16)    NULL,
    escalation_reason       VARCHAR(500)  NULL,
    ticket_id               BINARY(16)    NULL,
    messages_json           JSON          NOT NULL                COMMENT 'Array of {role, content, timestamp, model, tokens}',
    message_count           INT           NOT NULL DEFAULT 0,
    started_at              DATETIME(6)   NOT NULL,
    last_message_at         DATETIME(6)   NOT NULL,
    closed_at               DATETIME(6)   NULL,
    status                  ENUM('OPEN','BOT_HANDLING','AWAITING_AGENT','AGENT_HANDLING','RESOLVED','CLOSED','ABANDONED') NOT NULL DEFAULT 'OPEN',
    feedback_rating         INT           NULL                    COMMENT '1-5 satisfaction',
    feedback_comment        VARCHAR(1000) NULL,
    created_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by              VARCHAR(64)   NULL,
    updated_by              VARCHAR(64)   NULL,
    version                 BIGINT        NOT NULL DEFAULT 0,
    deleted_at              DATETIME(6)   NULL,
    PRIMARY KEY (id),
    INDEX idx_chat_user (user_id),
    INDEX idx_chat_status (status),
    INDEX idx_chat_ticket (ticket_id),
    INDEX idx_chat_user_status (user_id, status),
    INDEX idx_chat_last_message (last_message_at),
    INDEX idx_chat_deleted_at (deleted_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSSupportTicketsTbl — escalated support tickets, agent tracking
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSSupportTicketsTbl (
    id                      BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    ticket_number           VARCHAR(20)   NOT NULL                COMMENT 'Public-facing e.g. VS-T-000123',
    user_id                 BINARY(16)    NOT NULL,
    conversation_id         BINARY(16)    NULL,
    issue_type              ENUM('PROPERTY_SEARCH','PAYMENT_ISSUE','REPORT_FRAUD','KYC_HELP','SUBSCRIPTION','TECHNICAL','LISTING_HELP','REFUND','OTHER') NOT NULL,
    subject                 VARCHAR(255)  NOT NULL,
    description             TEXT          NULL,
    priority                ENUM('LOW','MEDIUM','HIGH','URGENT','CRITICAL') NOT NULL DEFAULT 'MEDIUM',
    status                  ENUM('OPEN','ASSIGNED','IN_PROGRESS','AWAITING_USER','RESOLVED','CLOSED','REOPENED') NOT NULL DEFAULT 'OPEN',
    assigned_agent_id       BINARY(16)    NULL,
    assigned_at             DATETIME(6)   NULL,
    first_response_at       DATETIME(6)   NULL,
    resolved_at             DATETIME(6)   NULL,
    closed_at               DATETIME(6)   NULL,
    resolution_summary      TEXT          NULL,
    sla_due_at              DATETIME(6)   NULL,
    sla_breached            TINYINT(1)    NOT NULL DEFAULT 0,
    tags_json               JSON          NULL,
    related_property_id     BINARY(16)    NULL,
    related_payment_id      BINARY(16)    NULL,
    created_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by              VARCHAR(64)   NULL,
    updated_by              VARCHAR(64)   NULL,
    version                 BIGINT        NOT NULL DEFAULT 0,
    deleted_at              DATETIME(6)   NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_tickets_number (ticket_number),
    INDEX idx_tickets_user (user_id),
    INDEX idx_tickets_status (status),
    INDEX idx_tickets_priority (priority),
    INDEX idx_tickets_agent (assigned_agent_id),
    INDEX idx_tickets_conversation (conversation_id),
    INDEX idx_tickets_status_priority (status, priority),
    INDEX idx_tickets_sla (sla_due_at, sla_breached),
    INDEX idx_tickets_deleted_at (deleted_at),
    CONSTRAINT fk_tickets_conversation FOREIGN KEY (conversation_id) REFERENCES VSChatConversationsTbl(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Back-link: chat conversation -> ticket
ALTER TABLE VSChatConversationsTbl
    ADD CONSTRAINT fk_chat_ticket FOREIGN KEY (ticket_id)
        REFERENCES VSSupportTicketsTbl(id) ON DELETE SET NULL;

-- ─────────────────────────────────────────────────────────────────
-- VSFAQTbl — frequently asked questions, categories, search terms
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSFAQTbl (
    id                  BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    category            ENUM('REGISTRATION','KYC','PROPERTY_LISTING','PROPERTY_SEARCH','PAYMENT','SUBSCRIPTION','RERA','SECURITY','PRIVACY','GENERAL') NOT NULL,
    question            VARCHAR(500)  NOT NULL,
    answer              TEXT          NOT NULL,
    answer_html         TEXT          NULL,
    keywords            VARCHAR(500)  NULL                COMMENT 'Comma-separated search terms',
    display_order       INT           NOT NULL DEFAULT 0,
    view_count          BIGINT        NOT NULL DEFAULT 0,
    helpful_count       INT           NOT NULL DEFAULT 0,
    not_helpful_count   INT           NOT NULL DEFAULT 0,
    locale              VARCHAR(10)   NOT NULL DEFAULT 'en',
    is_active           TINYINT(1)    NOT NULL DEFAULT 1,
    created_at          DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at          DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by          VARCHAR(64)   NULL,
    updated_by          VARCHAR(64)   NULL,
    version             BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    INDEX idx_faq_category (category),
    INDEX idx_faq_locale_active (locale, is_active),
    INDEX idx_faq_category_order (category, display_order),
    FULLTEXT INDEX ftx_faq (question, answer, keywords)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ─────────────────────────────────────────────────────────────────
-- VSAgentSessionsTbl — agent assignments, ticket handoffs, notes
-- ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS VSAgentSessionsTbl (
    id                      BINARY(16)    NOT NULL DEFAULT (UUID_TO_BIN(UUID(), 1)),
    agent_user_id           BINARY(16)    NOT NULL                COMMENT 'Agent (admin) user id',
    ticket_id               BINARY(16)    NOT NULL,
    conversation_id         BINARY(16)    NULL,
    session_started_at      DATETIME(6)   NOT NULL,
    session_ended_at        DATETIME(6)   NULL,
    handoff_from_agent_id   BINARY(16)    NULL,
    handoff_reason          VARCHAR(500)  NULL,
    private_notes           TEXT          NULL                    COMMENT 'Agent-only notes',
    actions_taken_json      JSON          NULL,
    resolution_outcome      ENUM('RESOLVED','ESCALATED','TRANSFERRED','REOPENED','NO_RESPONSE') NULL,
    response_time_seconds   INT           NULL,
    handle_time_seconds     INT           NULL,
    created_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at              DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    created_by              VARCHAR(64)   NULL,
    updated_by              VARCHAR(64)   NULL,
    version                 BIGINT        NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    INDEX idx_agent_sess_agent (agent_user_id),
    INDEX idx_agent_sess_ticket (ticket_id),
    INDEX idx_agent_sess_conversation (conversation_id),
    INDEX idx_agent_sess_outcome (resolution_outcome),
    CONSTRAINT fk_agent_sess_ticket FOREIGN KEY (ticket_id) REFERENCES VSSupportTicketsTbl(id) ON DELETE CASCADE,
    CONSTRAINT fk_agent_sess_conversation FOREIGN KEY (conversation_id) REFERENCES VSChatConversationsTbl(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
