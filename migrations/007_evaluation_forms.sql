-- ============================================================================
-- Phase 7: Evaluation & Forms
-- Scorecard Template, Scorecard, Form
-- ============================================================================

BEGIN;

-- --------------------------------------------------------------------------
-- 1. Scorecard Template
-- --------------------------------------------------------------------------
CREATE TABLE scorecard_templates (
    id          SERIAL PRIMARY KEY,
    agency_id   INTEGER      NOT NULL REFERENCES agencies(id),
    name        VARCHAR(255) NOT NULL,
    description TEXT,
    criteria    JSONB,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at  TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE INDEX idx_scorecard_templates_agency_id ON scorecard_templates (agency_id);

-- --------------------------------------------------------------------------
-- 2. Scorecard
-- --------------------------------------------------------------------------
CREATE TABLE scorecards (
    id                            SERIAL PRIMARY KEY,
    agency_id                     INTEGER     NOT NULL REFERENCES agencies(id),
    person_id                     INTEGER              REFERENCES people(id),
    job_id                        INTEGER              REFERENCES jobs(id),
    scorecard_template_id         INTEGER              REFERENCES scorecard_templates(id),
    scorecard_type_id             INTEGER              REFERENCES scorecard_types(id),
    scorecard_visibility_type_id  INTEGER              REFERENCES scorecard_visibility_types(id),
    recommendation_type_id        INTEGER              REFERENCES scorecard_recommendation_types(id),
    overall_rating                DECIMAL(3,1),
    comments                      TEXT,
    evaluator_id                  INTEGER              REFERENCES users(id),
    created_at                    TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at                    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_scorecards_agency_id ON scorecards (agency_id);
CREATE INDEX idx_scorecards_person_id ON scorecards (person_id);
CREATE INDEX idx_scorecards_job_id ON scorecards (job_id);
CREATE INDEX idx_scorecards_evaluator_id ON scorecards (evaluator_id);

-- --------------------------------------------------------------------------
-- 3. Form
-- --------------------------------------------------------------------------
CREATE TABLE forms (
    id          SERIAL PRIMARY KEY,
    agency_id   INTEGER      NOT NULL REFERENCES agencies(id),
    name        VARCHAR(255) NOT NULL,
    description TEXT,
    template_id INTEGER,
    fields      JSONB,
    is_active   BOOLEAN      NOT NULL DEFAULT true,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at  TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE INDEX idx_forms_agency_id ON forms (agency_id);

-- --------------------------------------------------------------------------
-- Person List Item (junction: Person <-> Person List)
-- --------------------------------------------------------------------------
CREATE TABLE person_list_items (
    id             SERIAL PRIMARY KEY,
    person_id      INTEGER     NOT NULL REFERENCES people(id),
    person_list_id INTEGER     NOT NULL REFERENCES person_lists(id) ON DELETE CASCADE,
    position       INTEGER,
    added_by_id    INTEGER              REFERENCES users(id),
    created_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at     TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_person_list_items_person_id ON person_list_items (person_id);
CREATE INDEX idx_person_list_items_list_id ON person_list_items (person_list_id);

-- --------------------------------------------------------------------------
-- Row-Level Security
-- --------------------------------------------------------------------------
ALTER TABLE scorecard_templates ENABLE ROW LEVEL SECURITY;
ALTER TABLE scorecards ENABLE ROW LEVEL SECURITY;
ALTER TABLE forms ENABLE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation_scorecard_templates ON scorecard_templates
    USING (agency_id = current_setting('app.current_agency_id')::INTEGER);

CREATE POLICY tenant_isolation_scorecards ON scorecards
    USING (agency_id = current_setting('app.current_agency_id')::INTEGER);

CREATE POLICY tenant_isolation_forms ON forms
    USING (agency_id = current_setting('app.current_agency_id')::INTEGER);

-- --------------------------------------------------------------------------
-- Updated-at triggers
-- --------------------------------------------------------------------------
CREATE TRIGGER trg_scorecard_templates_updated_at BEFORE UPDATE ON scorecard_templates
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_scorecards_updated_at BEFORE UPDATE ON scorecards
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_forms_updated_at BEFORE UPDATE ON forms
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_person_list_items_updated_at BEFORE UPDATE ON person_list_items
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

COMMIT;
