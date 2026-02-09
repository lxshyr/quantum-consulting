-- ============================================================================
-- Phase 4: Placements
-- Placement and Placement Split tables
-- ============================================================================

BEGIN;

-- --------------------------------------------------------------------------
-- 1. Placement
-- --------------------------------------------------------------------------
CREATE TABLE placements (
    id                   SERIAL PRIMARY KEY,
    agency_id            INTEGER      NOT NULL REFERENCES agencies(id),
    person_id            INTEGER      NOT NULL REFERENCES people(id),
    job_id               INTEGER      NOT NULL REFERENCES jobs(id),
    company_id           INTEGER      NOT NULL REFERENCES companies(id),
    status               VARCHAR(50),
    start_date           DATE,
    end_date             DATE,
    salary               DECIMAL(19,4),
    compensation_type_id INTEGER               REFERENCES compensation_types(id),
    currency_id          INTEGER               REFERENCES currencies(id),
    fee_type_id          INTEGER               REFERENCES fee_types(id),
    fee_amount           DECIMAL(19,4),
    fee_percentage       DECIMAL(5,2),
    bonus_amount         DECIMAL(19,4),
    billing_rate         DECIMAL(19,4),
    pay_rate             DECIMAL(19,4),
    notes                TEXT,
    custom_fields        JSONB,
    owner_id             INTEGER               REFERENCES users(id),
    created_at           TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at           TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE INDEX idx_placements_agency_id ON placements (agency_id);
CREATE INDEX idx_placements_person_id ON placements (person_id);
CREATE INDEX idx_placements_job_id ON placements (job_id);
CREATE INDEX idx_placements_company_id ON placements (company_id);
CREATE INDEX idx_placements_owner_id ON placements (owner_id);

-- --------------------------------------------------------------------------
-- 2. Placement Split
-- --------------------------------------------------------------------------
CREATE TABLE placement_splits (
    id               SERIAL PRIMARY KEY,
    placement_id     INTEGER      NOT NULL REFERENCES placements(id) ON DELETE CASCADE,
    user_id          INTEGER      NOT NULL REFERENCES users(id),
    split_percentage DECIMAL(5,2) NOT NULL,
    split_amount     DECIMAL(19,4),
    created_at       TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at       TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE INDEX idx_placement_splits_placement_id ON placement_splits (placement_id);
CREATE INDEX idx_placement_splits_user_id ON placement_splits (user_id);

-- --------------------------------------------------------------------------
-- Row-Level Security
-- --------------------------------------------------------------------------
ALTER TABLE placements ENABLE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation_placements ON placements
    USING (agency_id = current_setting('app.current_agency_id')::INTEGER);

-- --------------------------------------------------------------------------
-- Updated-at triggers
-- --------------------------------------------------------------------------
CREATE TRIGGER trg_placements_updated_at BEFORE UPDATE ON placements
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_placement_splits_updated_at BEFORE UPDATE ON placement_splits
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

COMMIT;
