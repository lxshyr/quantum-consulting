-- ============================================================================
-- Phase 8: Webhooks & Integration
-- Webhook config, Webhook Event Log, Merge Audit Log
-- ============================================================================

BEGIN;

-- --------------------------------------------------------------------------
-- 1. Webhook Configuration
-- --------------------------------------------------------------------------
CREATE TABLE webhooks (
    id          SERIAL PRIMARY KEY,
    agency_id   INTEGER      NOT NULL REFERENCES agencies(id),
    url         VARCHAR(1024) NOT NULL,
    item_type   VARCHAR(50)  NOT NULL,
    action      VARCHAR(50)  NOT NULL,
    is_active   BOOLEAN      NOT NULL DEFAULT true,
    secret      VARCHAR(255),
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at  TIMESTAMPTZ  NOT NULL DEFAULT now(),

    CONSTRAINT chk_webhooks_item_type CHECK (item_type IN (
        'candidate', 'company', 'deal', 'job', 'person',
        'person_education_profile', 'person_event',
        'person_job_profile', 'placement', 'placement_split'
    )),
    CONSTRAINT chk_webhooks_action CHECK (action IN ('create', 'update', 'destroy'))
);

CREATE INDEX idx_webhooks_agency_id ON webhooks (agency_id);

-- --------------------------------------------------------------------------
-- 2. Webhook Event Log
-- --------------------------------------------------------------------------
CREATE TABLE webhook_event_logs (
    id           SERIAL PRIMARY KEY,
    webhook_id   INTEGER     NOT NULL REFERENCES webhooks(id) ON DELETE CASCADE,
    agency_id    INTEGER     NOT NULL REFERENCES agencies(id),
    item_type    VARCHAR(50) NOT NULL,
    action       VARCHAR(50) NOT NULL,
    item_id      INTEGER     NOT NULL,
    payload      JSONB,
    response_code INTEGER,
    response_body TEXT,
    status       VARCHAR(50) NOT NULL DEFAULT 'pending',
    attempts     INTEGER     NOT NULL DEFAULT 0,
    last_attempt_at TIMESTAMPTZ,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_webhook_event_logs_webhook_id ON webhook_event_logs (webhook_id);
CREATE INDEX idx_webhook_event_logs_agency_id ON webhook_event_logs (agency_id);
CREATE INDEX idx_webhook_event_logs_status ON webhook_event_logs (status);
CREATE INDEX idx_webhook_event_logs_created_at ON webhook_event_logs (created_at);

-- --------------------------------------------------------------------------
-- 3. Merge Audit Log
-- --------------------------------------------------------------------------
CREATE TABLE merges (
    id              SERIAL PRIMARY KEY,
    agency_id       INTEGER      NOT NULL REFERENCES agencies(id),
    entity_type     VARCHAR(50)  NOT NULL,
    winner_id       INTEGER      NOT NULL,
    loser_id        INTEGER      NOT NULL,
    merged_by_id    INTEGER               REFERENCES users(id),
    merge_details   JSONB,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT now(),

    CONSTRAINT chk_merges_entity_type CHECK (entity_type IN ('Person', 'Company', 'Job'))
);

CREATE INDEX idx_merges_agency_id ON merges (agency_id);
CREATE INDEX idx_merges_entity_type ON merges (entity_type);
CREATE INDEX idx_merges_winner_id ON merges (entity_type, winner_id);
CREATE INDEX idx_merges_loser_id ON merges (entity_type, loser_id);

-- --------------------------------------------------------------------------
-- Row-Level Security
-- --------------------------------------------------------------------------
ALTER TABLE webhooks ENABLE ROW LEVEL SECURITY;
ALTER TABLE webhook_event_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE merges ENABLE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation_webhooks ON webhooks
    USING (agency_id = current_setting('app.current_agency_id')::INTEGER);

CREATE POLICY tenant_isolation_webhook_event_logs ON webhook_event_logs
    USING (agency_id = current_setting('app.current_agency_id')::INTEGER);

CREATE POLICY tenant_isolation_merges ON merges
    USING (agency_id = current_setting('app.current_agency_id')::INTEGER);

-- --------------------------------------------------------------------------
-- Updated-at triggers
-- --------------------------------------------------------------------------
CREATE TRIGGER trg_webhooks_updated_at BEFORE UPDATE ON webhooks
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

COMMIT;
