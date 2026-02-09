-- ============================================================================
-- Phase 1: Foundation
-- Agency, User, Reference/Lookup Tables, Geographic Hierarchy, Dynamic Fields
-- ============================================================================

BEGIN;

-- --------------------------------------------------------------------------
-- 1. Agency (top-level tenant)
-- --------------------------------------------------------------------------
CREATE TABLE agencies (
    id              SERIAL PRIMARY KEY,
    slug            VARCHAR(255) NOT NULL UNIQUE,
    name            VARCHAR(255) NOT NULL,
    domain          VARCHAR(255) NOT NULL,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE INDEX idx_agencies_slug ON agencies (slug);

-- --------------------------------------------------------------------------
-- 2. Users (agency team members)
-- --------------------------------------------------------------------------
CREATE TABLE users (
    id              SERIAL PRIMARY KEY,
    agency_id       INTEGER      NOT NULL REFERENCES agencies(id),
    email           VARCHAR(255) NOT NULL UNIQUE,
    name            VARCHAR(255) NOT NULL,
    role            VARCHAR(50)  NOT NULL,
    is_active       BOOLEAN      NOT NULL DEFAULT true,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE INDEX idx_users_agency_id ON users (agency_id);
CREATE INDEX idx_users_email ON users (email);

-- --------------------------------------------------------------------------
-- 3. Reference / Lookup Tables
--    Standard structure: id, name, description, is_active, sort_order
-- --------------------------------------------------------------------------

CREATE TABLE activity_types (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER
);

CREATE TABLE address_types (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER
);

CREATE TABLE bonus_payment_types (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER
);

CREATE TABLE bonus_types (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER
);

CREATE TABLE company_global_statuses (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER
);

CREATE TABLE company_types (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER
);

CREATE TABLE compensation_types (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER
);

CREATE TABLE currencies (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER
);

CREATE TABLE disability_statuses (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER
);

CREATE TABLE diversity_types (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER
);

CREATE TABLE education_types (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER
);

CREATE TABLE email_types (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER
);

CREATE TABLE ethnicities (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER
);

CREATE TABLE equity_types (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER
);

CREATE TABLE fee_types (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER
);

CREATE TABLE genders (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER
);

CREATE TABLE job_categories (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER
);

CREATE TABLE job_contact_types (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER
);

CREATE TABLE job_owner_types (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER
);

CREATE TABLE job_statuses (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER
);

CREATE TABLE job_types (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER
);

CREATE TABLE person_global_statuses (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER
);

CREATE TABLE person_types (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER
);

CREATE TABLE phone_types (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER
);

CREATE TABLE pronouns (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER
);

CREATE TABLE question_types (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER
);

CREATE TABLE scorecard_recommendation_types (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER
);

CREATE TABLE scorecard_types (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER
);

CREATE TABLE scorecard_visibility_types (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER
);

CREATE TABLE seniority_levels (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER
);

CREATE TABLE social_profile_types (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER
);

CREATE TABLE source_types (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER
);

CREATE TABLE veteran_statuses (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER
);

CREATE TABLE person_lists (
    id          SERIAL PRIMARY KEY,
    agency_id   INTEGER      NOT NULL REFERENCES agencies(id),
    name        VARCHAR(255) NOT NULL,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    sort_order  INTEGER,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at  TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE INDEX idx_person_lists_agency_id ON person_lists (agency_id);

-- --------------------------------------------------------------------------
-- 4. Geographic Hierarchy
-- --------------------------------------------------------------------------

CREATE TABLE countries (
    id        SERIAL PRIMARY KEY,
    name      VARCHAR(255) NOT NULL,
    code      VARCHAR(10)  NOT NULL UNIQUE,
    is_active BOOLEAN NOT NULL DEFAULT true
);

CREATE TABLE states (
    id         SERIAL PRIMARY KEY,
    country_id INTEGER      NOT NULL REFERENCES countries(id),
    name       VARCHAR(255) NOT NULL,
    code       VARCHAR(20),
    is_active  BOOLEAN NOT NULL DEFAULT true
);

CREATE INDEX idx_states_country_id ON states (country_id);

CREATE TABLE cities (
    id         SERIAL PRIMARY KEY,
    state_id   INTEGER      NOT NULL REFERENCES states(id),
    country_id INTEGER      NOT NULL REFERENCES countries(id),
    name       VARCHAR(255) NOT NULL,
    is_active  BOOLEAN NOT NULL DEFAULT true
);

CREATE INDEX idx_cities_state_id ON cities (state_id);
CREATE INDEX idx_cities_country_id ON cities (country_id);

-- --------------------------------------------------------------------------
-- 5. Dynamic Fields
-- --------------------------------------------------------------------------

CREATE TABLE dynamic_fields (
    id          SERIAL PRIMARY KEY,
    agency_id   INTEGER      NOT NULL REFERENCES agencies(id),
    item_type   VARCHAR(50)  NOT NULL,
    field_type  VARCHAR(50)  NOT NULL,
    name        VARCHAR(255) NOT NULL,
    is_required BOOLEAN      NOT NULL DEFAULT false,
    min_length  INTEGER,
    options     JSONB,
    sort_order  INTEGER,
    is_active   BOOLEAN      NOT NULL DEFAULT true,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at  TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE INDEX idx_dynamic_fields_agency_id ON dynamic_fields (agency_id);
CREATE INDEX idx_dynamic_fields_item_type ON dynamic_fields (agency_id, item_type);

CREATE TABLE dynamic_field_hierarchies (
    id               SERIAL PRIMARY KEY,
    dynamic_field_id INTEGER      NOT NULL REFERENCES dynamic_fields(id) ON DELETE CASCADE,
    parent_id        INTEGER               REFERENCES dynamic_field_hierarchies(id) ON DELETE CASCADE,
    name             VARCHAR(255) NOT NULL,
    sort_order       INTEGER,
    created_at       TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at       TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE INDEX idx_dynamic_field_hierarchies_field_id ON dynamic_field_hierarchies (dynamic_field_id);
CREATE INDEX idx_dynamic_field_hierarchies_parent_id ON dynamic_field_hierarchies (parent_id);

-- --------------------------------------------------------------------------
-- 6. Row-Level Security setup
-- --------------------------------------------------------------------------

-- Enable RLS on agency-scoped tables (more tables added in later migrations)
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE person_lists ENABLE ROW LEVEL SECURITY;
ALTER TABLE dynamic_fields ENABLE ROW LEVEL SECURITY;

-- RLS policies assume the app sets a session variable: app.current_agency_id
CREATE POLICY tenant_isolation_users ON users
    USING (agency_id = current_setting('app.current_agency_id')::INTEGER);

CREATE POLICY tenant_isolation_person_lists ON person_lists
    USING (agency_id = current_setting('app.current_agency_id')::INTEGER);

CREATE POLICY tenant_isolation_dynamic_fields ON dynamic_fields
    USING (agency_id = current_setting('app.current_agency_id')::INTEGER);

-- --------------------------------------------------------------------------
-- 7. updated_at trigger function (reusable across all tables)
-- --------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply triggers
CREATE TRIGGER trg_agencies_updated_at BEFORE UPDATE ON agencies
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_person_lists_updated_at BEFORE UPDATE ON person_lists
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_dynamic_fields_updated_at BEFORE UPDATE ON dynamic_fields
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_dynamic_field_hierarchies_updated_at BEFORE UPDATE ON dynamic_field_hierarchies
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

COMMIT;
