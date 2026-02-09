-- ============================================================================
-- Phase 3: Jobs & Hiring Pipeline
-- Workflow, Workflow Stage, Job, Job Candidate, Job Contact, Job Owner
-- ============================================================================

BEGIN;

-- --------------------------------------------------------------------------
-- 1. Workflow (Hiring Pipeline)
-- --------------------------------------------------------------------------
CREATE TABLE workflows (
    id          SERIAL PRIMARY KEY,
    agency_id   INTEGER      NOT NULL REFERENCES agencies(id),
    name        VARCHAR(255) NOT NULL,
    description TEXT,
    is_default  BOOLEAN      NOT NULL DEFAULT false,
    is_active   BOOLEAN      NOT NULL DEFAULT true,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at  TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE INDEX idx_workflows_agency_id ON workflows (agency_id);

-- --------------------------------------------------------------------------
-- 2. Workflow Stage
-- --------------------------------------------------------------------------
CREATE TABLE workflow_stages (
    id          SERIAL PRIMARY KEY,
    workflow_id INTEGER      NOT NULL REFERENCES workflows(id) ON DELETE CASCADE,
    name        VARCHAR(255) NOT NULL,
    position    INTEGER      NOT NULL,
    stage_type  VARCHAR(50),
    is_terminal BOOLEAN      NOT NULL DEFAULT false,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at  TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE INDEX idx_workflow_stages_workflow_id ON workflow_stages (workflow_id);

-- --------------------------------------------------------------------------
-- 3. Job
-- --------------------------------------------------------------------------
CREATE TABLE jobs (
    id                    SERIAL PRIMARY KEY,
    agency_id             INTEGER      NOT NULL REFERENCES agencies(id),
    company_id            INTEGER      NOT NULL REFERENCES companies(id),
    display_name          VARCHAR(255) NOT NULL,
    published_name        VARCHAR(255),
    role_title            VARCHAR(255),
    job_type_id           INTEGER      NOT NULL REFERENCES job_types(id),
    job_status_id         INTEGER      NOT NULL REFERENCES job_statuses(id),
    job_category_id       INTEGER               REFERENCES job_categories(id),
    description           TEXT,
    requirements          TEXT,
    location_city         VARCHAR(255),
    location_state        VARCHAR(255),
    location_country      VARCHAR(255),
    is_remote             BOOLEAN      NOT NULL DEFAULT false,
    salary_min            DECIMAL(19,4),
    salary_max            DECIMAL(19,4),
    compensation_type_id  INTEGER      NOT NULL REFERENCES compensation_types(id),
    currency_id           INTEGER               REFERENCES currencies(id),
    bonus_type_id         INTEGER               REFERENCES bonus_types(id),
    bonus_payment_type_id INTEGER               REFERENCES bonus_payment_types(id),
    bonus_amount          DECIMAL(19,4),
    equity_type_id        INTEGER               REFERENCES equity_types(id),
    equity_amount         VARCHAR(255),
    fee_type_id           INTEGER               REFERENCES fee_types(id),
    fee_amount            DECIMAL(19,4),
    fee_percentage        DECIMAL(5,2),
    seniority_level_id    INTEGER               REFERENCES seniority_levels(id),
    start_date            DATE,
    filled_date           DATE,
    closed_date           DATE,
    workflow_id           INTEGER               REFERENCES workflows(id),
    is_published          BOOLEAN      NOT NULL DEFAULT false,
    notes                 TEXT,
    tags                  JSONB,
    custom_fields         JSONB,
    owner_id              INTEGER               REFERENCES users(id),
    is_archived           BOOLEAN      NOT NULL DEFAULT false,
    merged_into_id        INTEGER               REFERENCES jobs(id),
    created_at            TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at            TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE INDEX idx_jobs_agency_id ON jobs (agency_id);
CREATE INDEX idx_jobs_agency_id_id ON jobs (agency_id, id);
CREATE INDEX idx_jobs_company_id ON jobs (company_id);
CREATE INDEX idx_jobs_job_status_id ON jobs (job_status_id);
CREATE INDEX idx_jobs_workflow_id ON jobs (workflow_id);
CREATE INDEX idx_jobs_owner_id ON jobs (owner_id);
CREATE INDEX idx_jobs_merged_into_id ON jobs (merged_into_id);

-- --------------------------------------------------------------------------
-- 4. Job Candidate (Candidate Pipeline)
-- --------------------------------------------------------------------------
CREATE TABLE job_candidates (
    id                SERIAL PRIMARY KEY,
    job_id            INTEGER     NOT NULL REFERENCES jobs(id),
    person_id         INTEGER     NOT NULL REFERENCES people(id),
    workflow_stage_id INTEGER              REFERENCES workflow_stages(id),
    status            VARCHAR(50),
    applied_at        TIMESTAMPTZ,
    source_type_id    INTEGER              REFERENCES source_types(id),
    rating            DECIMAL(3,1),
    notes             TEXT,
    is_rejected       BOOLEAN     NOT NULL DEFAULT false,
    rejected_at       TIMESTAMPTZ,
    rejection_reason  TEXT,
    created_at        TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at        TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT uq_job_candidates_job_person UNIQUE (job_id, person_id)
);

CREATE INDEX idx_job_candidates_job_id ON job_candidates (job_id);
CREATE INDEX idx_job_candidates_person_id ON job_candidates (person_id);
CREATE INDEX idx_job_candidates_workflow_stage_id ON job_candidates (workflow_stage_id);

-- --------------------------------------------------------------------------
-- 5. Job Contact
-- --------------------------------------------------------------------------
CREATE TABLE job_contacts (
    id                  SERIAL PRIMARY KEY,
    job_id              INTEGER     NOT NULL REFERENCES jobs(id),
    person_id           INTEGER     NOT NULL REFERENCES people(id),
    job_contact_type_id INTEGER              REFERENCES job_contact_types(id),
    is_primary          BOOLEAN     NOT NULL DEFAULT false,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_job_contacts_job_id ON job_contacts (job_id);
CREATE INDEX idx_job_contacts_person_id ON job_contacts (person_id);

-- --------------------------------------------------------------------------
-- 6. Job Owner
-- --------------------------------------------------------------------------
CREATE TABLE job_owners (
    id                SERIAL PRIMARY KEY,
    job_id            INTEGER     NOT NULL REFERENCES jobs(id),
    user_id           INTEGER     NOT NULL REFERENCES users(id),
    job_owner_type_id INTEGER              REFERENCES job_owner_types(id),
    is_primary        BOOLEAN     NOT NULL DEFAULT false,
    created_at        TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at        TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_job_owners_job_id ON job_owners (job_id);
CREATE INDEX idx_job_owners_user_id ON job_owners (user_id);

-- --------------------------------------------------------------------------
-- Row-Level Security
-- --------------------------------------------------------------------------
ALTER TABLE workflows ENABLE ROW LEVEL SECURITY;
ALTER TABLE jobs ENABLE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation_workflows ON workflows
    USING (agency_id = current_setting('app.current_agency_id')::INTEGER);

CREATE POLICY tenant_isolation_jobs ON jobs
    USING (agency_id = current_setting('app.current_agency_id')::INTEGER);

-- --------------------------------------------------------------------------
-- Updated-at triggers
-- --------------------------------------------------------------------------
CREATE TRIGGER trg_workflows_updated_at BEFORE UPDATE ON workflows
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_workflow_stages_updated_at BEFORE UPDATE ON workflow_stages
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_jobs_updated_at BEFORE UPDATE ON jobs
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_job_candidates_updated_at BEFORE UPDATE ON job_candidates
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_job_contacts_updated_at BEFORE UPDATE ON job_contacts
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_job_owners_updated_at BEFORE UPDATE ON job_owners
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

COMMIT;
