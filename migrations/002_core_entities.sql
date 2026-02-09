-- ============================================================================
-- Phase 2: Core Entities
-- Person, Company, Sub-resources, and Company-Person Association
-- ============================================================================

BEGIN;

-- --------------------------------------------------------------------------
-- 1. Company
-- --------------------------------------------------------------------------
CREATE TABLE companies (
    id                      SERIAL PRIMARY KEY,
    agency_id               INTEGER      NOT NULL REFERENCES agencies(id),
    name                    VARCHAR(255) NOT NULL,
    company_type_id         INTEGER               REFERENCES company_types(id),
    company_global_status_id INTEGER              REFERENCES company_global_statuses(id),
    industry                VARCHAR(255),
    website                 VARCHAR(512),
    description             TEXT,
    employee_count          INTEGER,
    revenue                 DECIMAL(19,4),
    currency_id             INTEGER               REFERENCES currencies(id),
    source_type_id          INTEGER               REFERENCES source_types(id),
    notes                   TEXT,
    tags                    JSONB,
    custom_fields           JSONB,
    owner_id                INTEGER               REFERENCES users(id),
    is_archived             BOOLEAN      NOT NULL DEFAULT false,
    merged_into_id          INTEGER               REFERENCES companies(id),
    created_at              TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at              TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE INDEX idx_companies_agency_id ON companies (agency_id);
CREATE INDEX idx_companies_agency_id_id ON companies (agency_id, id);
CREATE INDEX idx_companies_name ON companies (name);
CREATE INDEX idx_companies_owner_id ON companies (owner_id);
CREATE INDEX idx_companies_company_type_id ON companies (company_type_id);
CREATE INDEX idx_companies_merged_into_id ON companies (merged_into_id);

-- --------------------------------------------------------------------------
-- 2. Person (People)
-- --------------------------------------------------------------------------
CREATE TABLE people (
    id                      SERIAL PRIMARY KEY,
    agency_id               INTEGER      NOT NULL REFERENCES agencies(id),
    first_name              VARCHAR(255) NOT NULL,
    last_name               VARCHAR(255) NOT NULL,
    middle_name             VARCHAR(255),
    person_name             VARCHAR(512),
    title                   VARCHAR(255),
    person_type_id          INTEGER               REFERENCES person_types(id),
    person_global_status_id INTEGER               REFERENCES person_global_statuses(id),
    gender_id               INTEGER               REFERENCES genders(id),
    pronoun_id              INTEGER               REFERENCES pronouns(id),
    ethnicity_id            INTEGER               REFERENCES ethnicities(id),
    diversity_type_id       INTEGER               REFERENCES diversity_types(id),
    disability_status_id    INTEGER               REFERENCES disability_statuses(id),
    veteran_status_id       INTEGER               REFERENCES veteran_statuses(id),
    company_id              INTEGER               REFERENCES companies(id),
    source_type_id          INTEGER               REFERENCES source_types(id),
    seniority_level_id      INTEGER               REFERENCES seniority_levels(id),
    location_city           VARCHAR(255),
    location_state          VARCHAR(255),
    location_country        VARCHAR(255),
    notes                   TEXT,
    tags                    JSONB,
    custom_fields           JSONB,
    owner_id                INTEGER               REFERENCES users(id),
    is_archived             BOOLEAN      NOT NULL DEFAULT false,
    merged_into_id          INTEGER               REFERENCES people(id),
    created_at              TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at              TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE INDEX idx_people_agency_id ON people (agency_id);
CREATE INDEX idx_people_agency_id_id ON people (agency_id, id);
CREATE INDEX idx_people_name ON people (last_name, first_name);
CREATE INDEX idx_people_company_id ON people (company_id);
CREATE INDEX idx_people_owner_id ON people (owner_id);
CREATE INDEX idx_people_person_type_id ON people (person_type_id);
CREATE INDEX idx_people_merged_into_id ON people (merged_into_id);

-- --------------------------------------------------------------------------
-- 3. Emails (polymorphic: Person or Company)
-- --------------------------------------------------------------------------
CREATE TABLE emails (
    id              SERIAL PRIMARY KEY,
    emailable_type  VARCHAR(50)  NOT NULL,
    emailable_id    INTEGER      NOT NULL,
    email_type_id   INTEGER               REFERENCES email_types(id),
    address         VARCHAR(255) NOT NULL,
    is_primary      BOOLEAN      NOT NULL DEFAULT false,
    is_verified     BOOLEAN      NOT NULL DEFAULT false,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ  NOT NULL DEFAULT now(),

    CONSTRAINT chk_emails_emailable_type CHECK (emailable_type IN ('Person', 'Company'))
);

CREATE INDEX idx_emails_emailable ON emails (emailable_type, emailable_id);
CREATE INDEX idx_emails_address ON emails (address);

-- --------------------------------------------------------------------------
-- 4. Phones (polymorphic: Person or Company)
-- --------------------------------------------------------------------------
CREATE TABLE phones (
    id              SERIAL PRIMARY KEY,
    phoneable_type  VARCHAR(50) NOT NULL,
    phoneable_id    INTEGER     NOT NULL,
    phone_type_id   INTEGER              REFERENCES phone_types(id),
    number          VARCHAR(50) NOT NULL,
    extension       VARCHAR(20),
    country_code    VARCHAR(10),
    is_primary      BOOLEAN     NOT NULL DEFAULT false,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT chk_phones_phoneable_type CHECK (phoneable_type IN ('Person', 'Company'))
);

CREATE INDEX idx_phones_phoneable ON phones (phoneable_type, phoneable_id);

-- --------------------------------------------------------------------------
-- 5. Addresses (polymorphic: Person or Company)
-- --------------------------------------------------------------------------
CREATE TABLE addresses (
    id               SERIAL PRIMARY KEY,
    addressable_type VARCHAR(50)  NOT NULL,
    addressable_id   INTEGER      NOT NULL,
    address_type_id  INTEGER               REFERENCES address_types(id),
    street_1         VARCHAR(255),
    street_2         VARCHAR(255),
    city             VARCHAR(255),
    state            VARCHAR(255),
    postal_code      VARCHAR(50),
    country_id       INTEGER               REFERENCES countries(id),
    is_primary       BOOLEAN      NOT NULL DEFAULT false,
    created_at       TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at       TIMESTAMPTZ  NOT NULL DEFAULT now(),

    CONSTRAINT chk_addresses_addressable_type CHECK (addressable_type IN ('Person', 'Company'))
);

CREATE INDEX idx_addresses_addressable ON addresses (addressable_type, addressable_id);

-- --------------------------------------------------------------------------
-- 6. Documents (polymorphic: Person, Company, Job, PersonEvent)
-- --------------------------------------------------------------------------
CREATE TABLE documents (
    id                SERIAL PRIMARY KEY,
    documentable_type VARCHAR(50)   NOT NULL,
    documentable_id   INTEGER       NOT NULL,
    file_name         VARCHAR(255)  NOT NULL,
    file_type         VARCHAR(100),
    file_size         INTEGER,
    file_url          VARCHAR(1024),
    description       TEXT,
    uploaded_by_id    INTEGER                REFERENCES users(id),
    created_at        TIMESTAMPTZ   NOT NULL DEFAULT now(),
    updated_at        TIMESTAMPTZ   NOT NULL DEFAULT now(),

    CONSTRAINT chk_documents_documentable_type CHECK (documentable_type IN ('Person', 'Company', 'Job', 'PersonEvent'))
);

CREATE INDEX idx_documents_documentable ON documents (documentable_type, documentable_id);

-- --------------------------------------------------------------------------
-- 7. Education Profiles
-- --------------------------------------------------------------------------
CREATE TABLE education_profiles (
    id                SERIAL PRIMARY KEY,
    person_id         INTEGER      NOT NULL REFERENCES people(id) ON DELETE CASCADE,
    institution_name  VARCHAR(255),
    education_type_id INTEGER               REFERENCES education_types(id),
    field_of_study    VARCHAR(255),
    start_date        DATE,
    end_date          DATE,
    is_current        BOOLEAN      NOT NULL DEFAULT false,
    gpa               VARCHAR(20),
    description       TEXT,
    created_at        TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at        TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE INDEX idx_education_profiles_person_id ON education_profiles (person_id);

-- --------------------------------------------------------------------------
-- 8. Job Profiles (Work Experience)
-- --------------------------------------------------------------------------
CREATE TABLE job_profiles (
    id            SERIAL PRIMARY KEY,
    person_id     INTEGER      NOT NULL REFERENCES people(id) ON DELETE CASCADE,
    company_name  VARCHAR(255),
    company_id    INTEGER               REFERENCES companies(id),
    title         VARCHAR(255),
    start_date    DATE,
    end_date      DATE,
    is_current    BOOLEAN      NOT NULL DEFAULT false,
    description   TEXT,
    location      VARCHAR(255),
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at    TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE INDEX idx_job_profiles_person_id ON job_profiles (person_id);
CREATE INDEX idx_job_profiles_company_id ON job_profiles (company_id);

-- --------------------------------------------------------------------------
-- 9. Social Profiles
-- --------------------------------------------------------------------------
CREATE TABLE social_profiles (
    id                      SERIAL PRIMARY KEY,
    person_id               INTEGER       NOT NULL REFERENCES people(id) ON DELETE CASCADE,
    social_profile_type_id  INTEGER                REFERENCES social_profile_types(id),
    url                     VARCHAR(1024) NOT NULL,
    username                VARCHAR(255),
    created_at              TIMESTAMPTZ   NOT NULL DEFAULT now(),
    updated_at              TIMESTAMPTZ   NOT NULL DEFAULT now()
);

CREATE INDEX idx_social_profiles_person_id ON social_profiles (person_id);

-- --------------------------------------------------------------------------
-- 10. Resumes
-- --------------------------------------------------------------------------
CREATE TABLE resumes (
    id              SERIAL PRIMARY KEY,
    person_id       INTEGER       NOT NULL REFERENCES people(id) ON DELETE CASCADE,
    file_name       VARCHAR(255)  NOT NULL,
    file_type       VARCHAR(100),
    file_url        VARCHAR(1024),
    is_primary      BOOLEAN       NOT NULL DEFAULT false,
    parsed_data     JSONB,
    uploaded_by_id  INTEGER                REFERENCES users(id),
    created_at      TIMESTAMPTZ   NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ   NOT NULL DEFAULT now()
);

CREATE INDEX idx_resumes_person_id ON resumes (person_id);

-- --------------------------------------------------------------------------
-- 11. SMS Opt-Ins
-- --------------------------------------------------------------------------
CREATE TABLE sms_opt_ins (
    id           SERIAL PRIMARY KEY,
    person_id    INTEGER     NOT NULL REFERENCES people(id) ON DELETE CASCADE,
    phone_id     INTEGER              REFERENCES phones(id),
    opted_in     BOOLEAN     NOT NULL,
    opted_in_at  TIMESTAMPTZ,
    opted_out_at TIMESTAMPTZ,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_sms_opt_ins_person_id ON sms_opt_ins (person_id);

-- --------------------------------------------------------------------------
-- 12. Company-Person Association
-- --------------------------------------------------------------------------
CREATE TABLE company_person_associations (
    id          SERIAL PRIMARY KEY,
    company_id  INTEGER      NOT NULL REFERENCES companies(id),
    person_id   INTEGER      NOT NULL REFERENCES people(id),
    title       VARCHAR(255),
    is_current  BOOLEAN      NOT NULL DEFAULT true,
    start_date  DATE,
    end_date    DATE,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at  TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE INDEX idx_company_person_company_id ON company_person_associations (company_id);
CREATE INDEX idx_company_person_person_id ON company_person_associations (person_id);

-- --------------------------------------------------------------------------
-- Row-Level Security
-- --------------------------------------------------------------------------
ALTER TABLE companies ENABLE ROW LEVEL SECURITY;
ALTER TABLE people ENABLE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation_companies ON companies
    USING (agency_id = current_setting('app.current_agency_id')::INTEGER);

CREATE POLICY tenant_isolation_people ON people
    USING (agency_id = current_setting('app.current_agency_id')::INTEGER);

-- --------------------------------------------------------------------------
-- Updated-at triggers
-- --------------------------------------------------------------------------
CREATE TRIGGER trg_companies_updated_at BEFORE UPDATE ON companies
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_people_updated_at BEFORE UPDATE ON people
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_emails_updated_at BEFORE UPDATE ON emails
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_phones_updated_at BEFORE UPDATE ON phones
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_addresses_updated_at BEFORE UPDATE ON addresses
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_documents_updated_at BEFORE UPDATE ON documents
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_education_profiles_updated_at BEFORE UPDATE ON education_profiles
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_job_profiles_updated_at BEFORE UPDATE ON job_profiles
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_social_profiles_updated_at BEFORE UPDATE ON social_profiles
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_resumes_updated_at BEFORE UPDATE ON resumes
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_sms_opt_ins_updated_at BEFORE UPDATE ON sms_opt_ins
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_company_person_assoc_updated_at BEFORE UPDATE ON company_person_associations
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

COMMIT;
