-- ============================================================================
-- Phase 5: Sales Pipeline (Deals)
-- Deal Workflow, Deal Workflow Stage, Deal, Deal Event, Deal Job Link
-- ============================================================================

BEGIN;

-- --------------------------------------------------------------------------
-- 1. Deal Workflow (Sales Pipeline)
-- --------------------------------------------------------------------------
CREATE TABLE deal_workflows (
    id          SERIAL PRIMARY KEY,
    agency_id   INTEGER      NOT NULL REFERENCES agencies(id),
    name        VARCHAR(255) NOT NULL,
    description TEXT,
    is_default  BOOLEAN      NOT NULL DEFAULT false,
    is_active   BOOLEAN      NOT NULL DEFAULT true,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at  TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE INDEX idx_deal_workflows_agency_id ON deal_workflows (agency_id);

-- --------------------------------------------------------------------------
-- 2. Deal Workflow Stage
-- --------------------------------------------------------------------------
CREATE TABLE deal_workflow_stages (
    id               SERIAL PRIMARY KEY,
    deal_workflow_id INTEGER      NOT NULL REFERENCES deal_workflows(id) ON DELETE CASCADE,
    name             VARCHAR(255) NOT NULL,
    position         INTEGER      NOT NULL,
    win_probability  DECIMAL(5,2),
    is_terminal      BOOLEAN      NOT NULL DEFAULT false,
    created_at       TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at       TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE INDEX idx_deal_workflow_stages_workflow_id ON deal_workflow_stages (deal_workflow_id);

-- --------------------------------------------------------------------------
-- 3. Deal
-- --------------------------------------------------------------------------
CREATE TABLE deals (
    id                  SERIAL PRIMARY KEY,
    agency_id           INTEGER      NOT NULL REFERENCES agencies(id),
    name                VARCHAR(255) NOT NULL,
    deal_value          DECIMAL(19,4),
    expected_deal_value DECIMAL(19,4),
    currency_id         INTEGER               REFERENCES currencies(id),
    status              VARCHAR(50)  NOT NULL,
    deal_workflow_id    INTEGER               REFERENCES deal_workflows(id),
    stage_id            INTEGER               REFERENCES deal_workflow_stages(id),
    win_probability     DECIMAL(5,2),
    expected_close_date DATE,
    rotting_age         INTEGER,
    company_id          INTEGER               REFERENCES companies(id),
    owner_id            INTEGER      NOT NULL REFERENCES users(id),
    notes               TEXT,
    tags                JSONB,
    custom_fields       JSONB,
    created_at          TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE INDEX idx_deals_agency_id ON deals (agency_id);
CREATE INDEX idx_deals_company_id ON deals (company_id);
CREATE INDEX idx_deals_owner_id ON deals (owner_id);
CREATE INDEX idx_deals_deal_workflow_id ON deals (deal_workflow_id);
CREATE INDEX idx_deals_stage_id ON deals (stage_id);
CREATE INDEX idx_deals_status ON deals (status);

-- --------------------------------------------------------------------------
-- 4. Deal Event
-- --------------------------------------------------------------------------
CREATE TABLE deal_events (
    id               SERIAL PRIMARY KEY,
    deal_id          INTEGER     NOT NULL REFERENCES deals(id) ON DELETE CASCADE,
    activity_type_id INTEGER              REFERENCES activity_types(id),
    subject          VARCHAR(255),
    description      TEXT,
    event_date       TIMESTAMPTZ,
    user_id          INTEGER              REFERENCES users(id),
    created_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at       TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_deal_events_deal_id ON deal_events (deal_id);

-- --------------------------------------------------------------------------
-- 5. Deal Job Link (junction)
-- --------------------------------------------------------------------------
CREATE TABLE deal_job_links (
    id         SERIAL PRIMARY KEY,
    deal_id    INTEGER     NOT NULL REFERENCES deals(id) ON DELETE CASCADE,
    job_id     INTEGER     NOT NULL REFERENCES jobs(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT uq_deal_job_links UNIQUE (deal_id, job_id)
);

CREATE INDEX idx_deal_job_links_deal_id ON deal_job_links (deal_id);
CREATE INDEX idx_deal_job_links_job_id ON deal_job_links (job_id);

-- --------------------------------------------------------------------------
-- Row-Level Security
-- --------------------------------------------------------------------------
ALTER TABLE deal_workflows ENABLE ROW LEVEL SECURITY;
ALTER TABLE deals ENABLE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation_deal_workflows ON deal_workflows
    USING (agency_id = current_setting('app.current_agency_id')::INTEGER);

CREATE POLICY tenant_isolation_deals ON deals
    USING (agency_id = current_setting('app.current_agency_id')::INTEGER);

-- --------------------------------------------------------------------------
-- Updated-at triggers
-- --------------------------------------------------------------------------
CREATE TRIGGER trg_deal_workflows_updated_at BEFORE UPDATE ON deal_workflows
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_deal_workflow_stages_updated_at BEFORE UPDATE ON deal_workflow_stages
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_deals_updated_at BEFORE UPDATE ON deals
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_deal_events_updated_at BEFORE UPDATE ON deal_events
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

COMMIT;
