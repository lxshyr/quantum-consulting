-- ============================================================================
-- Phase 6: Communication & Activity
-- Person Event, SMS Message, Email Tracking, Schedule Item
-- ============================================================================

BEGIN;

-- --------------------------------------------------------------------------
-- 1. Person Event (Activity)
-- --------------------------------------------------------------------------
CREATE TABLE person_events (
    id               SERIAL PRIMARY KEY,
    agency_id        INTEGER     NOT NULL REFERENCES agencies(id),
    person_id        INTEGER     NOT NULL REFERENCES people(id),
    activity_type_id INTEGER              REFERENCES activity_types(id),
    subject          VARCHAR(255),
    description      TEXT,
    event_date       TIMESTAMPTZ,
    duration_minutes INTEGER,
    job_id           INTEGER              REFERENCES jobs(id),
    user_id          INTEGER              REFERENCES users(id),
    created_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at       TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_person_events_agency_id ON person_events (agency_id);
CREATE INDEX idx_person_events_person_id ON person_events (person_id);
CREATE INDEX idx_person_events_job_id ON person_events (job_id);
CREATE INDEX idx_person_events_user_id ON person_events (user_id);

-- --------------------------------------------------------------------------
-- 2. SMS Message
-- --------------------------------------------------------------------------
CREATE TABLE sms_messages (
    id         SERIAL PRIMARY KEY,
    agency_id  INTEGER     NOT NULL REFERENCES agencies(id),
    person_id  INTEGER     NOT NULL REFERENCES people(id),
    phone_id   INTEGER              REFERENCES phones(id),
    sender_id  INTEGER              REFERENCES users(id),
    body       TEXT        NOT NULL,
    direction  VARCHAR(20),
    status     VARCHAR(50),
    sent_at    TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_sms_messages_agency_id ON sms_messages (agency_id);
CREATE INDEX idx_sms_messages_person_id ON sms_messages (person_id);
CREATE INDEX idx_sms_messages_sender_id ON sms_messages (sender_id);

-- --------------------------------------------------------------------------
-- 3. Email Tracking
-- --------------------------------------------------------------------------
CREATE TABLE email_tracking (
    id            SERIAL PRIMARY KEY,
    agency_id     INTEGER      NOT NULL REFERENCES agencies(id),
    person_id     INTEGER               REFERENCES people(id),
    email_address VARCHAR(255),
    subject       VARCHAR(500),
    sender_id     INTEGER               REFERENCES users(id),
    opened        BOOLEAN      NOT NULL DEFAULT false,
    opened_at     TIMESTAMPTZ,
    open_count    INTEGER      NOT NULL DEFAULT 0,
    clicked       BOOLEAN      NOT NULL DEFAULT false,
    clicked_at    TIMESTAMPTZ,
    click_count   INTEGER      NOT NULL DEFAULT 0,
    sent_at       TIMESTAMPTZ,
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at    TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE INDEX idx_email_tracking_agency_id ON email_tracking (agency_id);
CREATE INDEX idx_email_tracking_person_id ON email_tracking (person_id);
CREATE INDEX idx_email_tracking_sender_id ON email_tracking (sender_id);

-- --------------------------------------------------------------------------
-- 4. Schedule Item
-- --------------------------------------------------------------------------
CREATE TABLE schedule_items (
    id          SERIAL PRIMARY KEY,
    agency_id   INTEGER      NOT NULL REFERENCES agencies(id),
    title       VARCHAR(255) NOT NULL,
    description TEXT,
    start_time  TIMESTAMPTZ  NOT NULL,
    end_time    TIMESTAMPTZ,
    is_all_day  BOOLEAN      NOT NULL DEFAULT false,
    person_id   INTEGER               REFERENCES people(id),
    job_id      INTEGER               REFERENCES jobs(id),
    user_id     INTEGER               REFERENCES users(id),
    status      VARCHAR(50),
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at  TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE INDEX idx_schedule_items_agency_id ON schedule_items (agency_id);
CREATE INDEX idx_schedule_items_person_id ON schedule_items (person_id);
CREATE INDEX idx_schedule_items_job_id ON schedule_items (job_id);
CREATE INDEX idx_schedule_items_user_id ON schedule_items (user_id);
CREATE INDEX idx_schedule_items_start_time ON schedule_items (start_time);

-- --------------------------------------------------------------------------
-- Row-Level Security
-- --------------------------------------------------------------------------
ALTER TABLE person_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE sms_messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE email_tracking ENABLE ROW LEVEL SECURITY;
ALTER TABLE schedule_items ENABLE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation_person_events ON person_events
    USING (agency_id = current_setting('app.current_agency_id')::INTEGER);

CREATE POLICY tenant_isolation_sms_messages ON sms_messages
    USING (agency_id = current_setting('app.current_agency_id')::INTEGER);

CREATE POLICY tenant_isolation_email_tracking ON email_tracking
    USING (agency_id = current_setting('app.current_agency_id')::INTEGER);

CREATE POLICY tenant_isolation_schedule_items ON schedule_items
    USING (agency_id = current_setting('app.current_agency_id')::INTEGER);

-- --------------------------------------------------------------------------
-- Updated-at triggers
-- --------------------------------------------------------------------------
CREATE TRIGGER trg_person_events_updated_at BEFORE UPDATE ON person_events
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_sms_messages_updated_at BEFORE UPDATE ON sms_messages
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_email_tracking_updated_at BEFORE UPDATE ON email_tracking
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_schedule_items_updated_at BEFORE UPDATE ON schedule_items
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

COMMIT;
