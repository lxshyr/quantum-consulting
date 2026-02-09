# Loxo Data Schema Rebuild Plan

## Overview

This document provides a comprehensive plan to rebuild the data schema for Quantum Consulting based on the [Loxo API specification](https://loxo.readme.io/reference/loxo-api). Loxo is a Talent Intelligence Platform that combines an ATS (Applicant Tracking System) and CRM (Customer Relationship Management) for recruiting agencies.

The schema covers all entities, their fields, relationships, and reference/lookup data required to model the full Loxo data domain.

---

## Table of Contents

1. [Core Entities](#1-core-entities)
2. [Sub-Resource / Child Entities](#2-sub-resource--child-entities)
3. [Junction / Association Entities](#3-junction--association-entities)
4. [Workflow & Pipeline Entities](#4-workflow--pipeline-entities)
5. [Communication Entities](#5-communication-entities)
6. [Reference / Lookup Tables](#6-reference--lookup-tables)
7. [Entity Relationship Diagram (ERD) Summary](#7-entity-relationship-diagram-erd-summary)
8. [Implementation Phases](#8-implementation-phases)
9. [Migration & Data Integrity Considerations](#9-migration--data-integrity-considerations)

---

## 1. Core Entities

### 1.1 Agency

The top-level tenant entity. All data is scoped by `agency_slug`.

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique agency identifier |
| slug | VARCHAR(255) | UNIQUE, NOT NULL | URL-safe agency identifier (used in all API paths) |
| name | VARCHAR(255) | NOT NULL | Agency display name |
| domain | VARCHAR(255) | NOT NULL | Agency domain for API base URL |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

---

### 1.2 Person (People)

The central entity representing candidates, contacts, and individuals in the recruiting pipeline.

**API Endpoints:** `POST/GET /{agency_slug}/people`, `GET/PUT /{agency_slug}/people/{id}`, `POST /{agency_slug}/people/{id}/merge`

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique person identifier |
| agency_id | FK | NOT NULL | Owning agency |
| first_name | VARCHAR(255) | NOT NULL | First name |
| last_name | VARCHAR(255) | NOT NULL | Last name |
| middle_name | VARCHAR(255) | | Middle name |
| person_name | VARCHAR(512) | | Full display name (computed or stored) |
| title | VARCHAR(255) | | Current job title |
| person_type_id | FK | | Reference to person type (Candidate, Contact, etc.) |
| person_global_status_id | FK | | Global status reference |
| gender_id | FK | | Gender reference |
| pronoun_id | FK | | Pronoun reference |
| ethnicity_id | FK | | Ethnicity reference |
| diversity_type_id | FK | | Diversity type reference |
| disability_status_id | FK | | Disability status reference |
| veteran_status_id | FK | | Veteran status reference |
| company_id | FK | | Current company association |
| source_type_id | FK | | How person was sourced |
| seniority_level_id | FK | | Seniority level reference |
| location_city | VARCHAR(255) | | City |
| location_state | VARCHAR(255) | | State/Province |
| location_country | VARCHAR(255) | | Country |
| notes | TEXT | | Free-text notes |
| tags | TEXT/JSON | | Custom tags |
| custom_fields | JSON | | Dynamic/custom field values |
| owner_id | FK | | Assigned user/recruiter |
| is_archived | BOOLEAN | DEFAULT false | Soft delete/archive flag |
| merged_into_id | FK | | If merged, reference to surviving record |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

---

### 1.3 Company

Organizations that are clients, prospects, or employers of candidates.

**API Endpoints:** `POST/GET /{agency_slug}/companies`, `GET/PUT /{agency_slug}/companies/{id}`, `POST /{agency_slug}/companies/{id}/merge`

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique company identifier |
| agency_id | FK | NOT NULL | Owning agency |
| name | VARCHAR(255) | NOT NULL | Company name |
| company_type_id | FK | | Reference to company type |
| company_global_status_id | FK | | Global status reference |
| industry | VARCHAR(255) | | Industry classification |
| website | VARCHAR(512) | | Company website URL |
| description | TEXT | | Company description |
| employee_count | INTEGER | | Number of employees |
| revenue | DECIMAL | | Annual revenue |
| currency_id | FK | | Currency for revenue |
| source_type_id | FK | | How company was sourced |
| notes | TEXT | | Free-text notes |
| tags | TEXT/JSON | | Custom tags |
| custom_fields | JSON | | Dynamic/custom field values |
| owner_id | FK | | Assigned user/account manager |
| is_archived | BOOLEAN | DEFAULT false | Soft delete/archive flag |
| merged_into_id | FK | | If merged, reference to surviving record |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

---

### 1.4 Job

Open positions/requisitions tied to a company, with associated candidates in a hiring pipeline.

**API Endpoints:** `POST/GET /{agency_slug}/jobs`, `GET/PUT/DELETE /{agency_slug}/jobs/{id}`, `POST /{agency_slug}/jobs/{id}/merge`, `POST /{agency_slug}/jobs/{job_id}/apply`

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique job identifier |
| agency_id | FK | NOT NULL | Owning agency |
| company_id | FK | NOT NULL | Associated company (required for creation) |
| display_name | VARCHAR(255) | NOT NULL | Internal job title visible to team |
| published_name | VARCHAR(255) | | External title shown to applicants |
| role_title | VARCHAR(255) | | Standardized role classification |
| job_type_id | FK | NOT NULL | Reference to job type (required for creation) |
| job_status_id | FK | NOT NULL | Job status (Active, Open, Closed, Filled) |
| job_category_id | FK | | Job category/tag |
| description | TEXT | | Full job description (HTML/Markdown) |
| requirements | TEXT | | Job requirements |
| location_city | VARCHAR(255) | | Job location city |
| location_state | VARCHAR(255) | | Job location state |
| location_country | VARCHAR(255) | | Job location country |
| is_remote | BOOLEAN | DEFAULT false | Remote work flag |
| salary_min | DECIMAL | | Minimum salary |
| salary_max | DECIMAL | | Maximum salary |
| compensation_type_id | FK | NOT NULL | Salary/compensation type (required) |
| currency_id | FK | | Currency for salary |
| bonus_type_id | FK | | Bonus type reference |
| bonus_payment_type_id | FK | | Bonus payment type reference |
| bonus_amount | DECIMAL | | Bonus amount |
| equity_type_id | FK | | Equity type reference |
| equity_amount | VARCHAR(255) | | Equity details |
| fee_type_id | FK | | Fee type (for recruiting fee) |
| fee_amount | DECIMAL | | Fee amount |
| fee_percentage | DECIMAL | | Fee percentage |
| seniority_level_id | FK | | Seniority level |
| start_date | DATE | | Job start date (required for publishing) |
| filled_date | DATE | | Date job was filled |
| closed_date | DATE | | Date job was closed |
| workflow_id | FK | | Associated hiring workflow |
| is_published | BOOLEAN | DEFAULT false | Published to job boards |
| notes | TEXT | | Internal notes |
| tags | TEXT/JSON | | Custom tags |
| custom_fields | JSON | | Dynamic/custom field values |
| owner_id | FK | | Primary recruiter/owner |
| is_archived | BOOLEAN | DEFAULT false | Soft delete flag |
| merged_into_id | FK | | If merged, reference to surviving record |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

---

### 1.5 Deal

Sales pipeline opportunities tracking business development activities.

**API Endpoints:** `POST/GET /{agency_slug}/deals`, `GET/PUT /{agency_slug}/deals/{id}`

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique deal identifier |
| agency_id | FK | NOT NULL | Owning agency |
| name | VARCHAR(255) | NOT NULL | Deal name/title |
| deal_value | DECIMAL | | Monetary value of the deal |
| expected_deal_value | DECIMAL | | Calculated: deal_value x win_probability |
| currency_id | FK | | Currency for deal value |
| status | VARCHAR(50) | NOT NULL | In Progress, Won, Lost |
| deal_workflow_id | FK | | Associated deal pipeline/workflow |
| stage_id | FK | | Current stage in pipeline |
| win_probability | DECIMAL | | Confidence percentage (0-100) |
| expected_close_date | DATE | | Projected close date |
| rotting_age | INTEGER | | Days threshold for stale deal alert |
| company_id | FK | | Associated company |
| owner_id | FK | NOT NULL | Assigned sales owner |
| notes | TEXT | | Free-text notes |
| tags | TEXT/JSON | | Custom tags |
| custom_fields | JSON | | Dynamic/custom field values |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

---

### 1.6 Placement

Records of successful hires - created when a candidate reaches "Hired/Placed" stage.

**API Endpoints:** `POST/GET /{agency_slug}/placements`, `GET/PUT/DELETE /{agency_slug}/placements/{id}`

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique placement identifier |
| agency_id | FK | NOT NULL | Owning agency |
| person_id | FK | NOT NULL | Placed candidate |
| job_id | FK | NOT NULL | Job filled |
| company_id | FK | NOT NULL | Hiring company |
| status | VARCHAR(50) | | Placement status |
| start_date | DATE | | Candidate start date |
| end_date | DATE | | End date (for contract placements) |
| salary | DECIMAL | | Placement salary |
| compensation_type_id | FK | | Compensation type |
| currency_id | FK | | Currency |
| fee_type_id | FK | | Fee structure type |
| fee_amount | DECIMAL | | Placement fee amount |
| fee_percentage | DECIMAL | | Placement fee percentage |
| bonus_amount | DECIMAL | | Bonus |
| billing_rate | DECIMAL | | For contract: billing rate |
| pay_rate | DECIMAL | | For contract: pay rate |
| notes | TEXT | | Notes |
| custom_fields | JSON | | Dynamic/custom field values |
| owner_id | FK | | Responsible recruiter |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

**Related:** `placement_split` (webhook item_type) implies a Placement Split sub-entity for split fee tracking.

---

### 1.7 Scorecard

Interview evaluations and candidate assessments, optionally using templates.

**API Endpoints:** `POST/GET /{agency_slug}/scorecards`, `GET/PUT/DELETE /{agency_slug}/scorecards/{id}`

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique scorecard identifier |
| agency_id | FK | NOT NULL | Owning agency |
| person_id | FK | | Evaluated candidate |
| job_id | FK | | Associated job |
| scorecard_template_id | FK | | Template used |
| scorecard_type_id | FK | | Type reference |
| scorecard_visibility_type_id | FK | | Visibility (private/shared) |
| recommendation_type_id | FK | | Recommendation (Hire/No Hire/etc.) |
| overall_rating | DECIMAL | | Overall score |
| comments | TEXT | | Evaluator comments |
| evaluator_id | FK | | User who completed the scorecard |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

### 1.7.1 Scorecard Template

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique template identifier |
| agency_id | FK | NOT NULL | Owning agency |
| name | VARCHAR(255) | NOT NULL | Template name |
| description | TEXT | | Template description |
| criteria | JSON | | Evaluation criteria definitions |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

---

### 1.8 Form

Custom forms for data collection.

**API Endpoints:** `POST/GET /{agency_slug}/forms`, `GET/PUT/DELETE /{agency_slug}/forms/{id}`

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique form identifier |
| agency_id | FK | NOT NULL | Owning agency |
| name | VARCHAR(255) | NOT NULL | Form name |
| description | TEXT | | Form description |
| template_id | FK | | Associated form template |
| fields | JSON | | Form field definitions |
| is_active | BOOLEAN | DEFAULT true | Active flag |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

---

### 1.9 User

Agency team members (recruiters, admins, managers).

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique user identifier |
| agency_id | FK | NOT NULL | Agency membership |
| email | VARCHAR(255) | UNIQUE, NOT NULL | Login email |
| name | VARCHAR(255) | NOT NULL | Full name |
| role | VARCHAR(50) | NOT NULL | Admin, Recruiter, etc. |
| is_active | BOOLEAN | DEFAULT true | Active flag |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

---

## 2. Sub-Resource / Child Entities

### 2.1 Address

Polymorphic addresses for People and Companies.

**API Endpoints:** `CRUD /{agency_slug}/companies/{company_id}/addresses`

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique address identifier |
| addressable_type | VARCHAR(50) | NOT NULL | 'Person' or 'Company' |
| addressable_id | FK | NOT NULL | Parent entity ID |
| address_type_id | FK | | Address type (Home, Work, etc.) |
| street_1 | VARCHAR(255) | | Street line 1 |
| street_2 | VARCHAR(255) | | Street line 2 |
| city | VARCHAR(255) | | City |
| state | VARCHAR(255) | | State/Province |
| postal_code | VARCHAR(50) | | ZIP/Postal code |
| country_id | FK | | Country reference |
| is_primary | BOOLEAN | DEFAULT false | Primary address flag |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

---

### 2.2 Email

Contact emails for People and Companies (polymorphic).

**API Endpoints:** `CRUD /{agency_slug}/people/{person_id}/emails`, `CRUD /{agency_slug}/companies/{company_id}/emails`

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique email identifier |
| emailable_type | VARCHAR(50) | NOT NULL | 'Person' or 'Company' |
| emailable_id | FK | NOT NULL | Parent entity ID |
| email_type_id | FK | | Email type (Personal, Work, etc.) |
| address | VARCHAR(255) | NOT NULL | Email address |
| is_primary | BOOLEAN | DEFAULT false | Primary email flag |
| is_verified | BOOLEAN | DEFAULT false | Verification status |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

---

### 2.3 Phone

Contact phone numbers for People and Companies (polymorphic).

**API Endpoints:** `CRUD /{agency_slug}/people/{person_id}/phones`, `CRUD /{agency_slug}/companies/{company_id}/phones`

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique phone identifier |
| phoneable_type | VARCHAR(50) | NOT NULL | 'Person' or 'Company' |
| phoneable_id | FK | NOT NULL | Parent entity ID |
| phone_type_id | FK | | Phone type (Mobile, Work, Home, etc.) |
| number | VARCHAR(50) | NOT NULL | Phone number |
| extension | VARCHAR(20) | | Extension |
| country_code | VARCHAR(10) | | Country dialing code |
| is_primary | BOOLEAN | DEFAULT false | Primary phone flag |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

---

### 2.4 Document

File attachments for People, Companies, Jobs, and Person Events (polymorphic).

**API Endpoints:** `POST/DELETE /{agency_slug}/{parent}/{parent_id}/documents`

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique document identifier |
| documentable_type | VARCHAR(50) | NOT NULL | Parent entity type |
| documentable_id | FK | NOT NULL | Parent entity ID |
| file_name | VARCHAR(255) | NOT NULL | Original file name |
| file_type | VARCHAR(100) | | MIME type |
| file_size | INTEGER | | Size in bytes |
| file_url | VARCHAR(1024) | | Storage URL/path |
| description | TEXT | | Document description |
| uploaded_by_id | FK | | User who uploaded |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

---

### 2.5 Education Profile

Educational background entries for a person.

**API Endpoints:** `CRUD /{agency_slug}/people/{person_id}/education_profiles`

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique education profile identifier |
| person_id | FK | NOT NULL | Associated person |
| institution_name | VARCHAR(255) | | School/University name |
| education_type_id | FK | | Degree type (Bachelor's, Master's, etc.) |
| field_of_study | VARCHAR(255) | | Major/Field of study |
| start_date | DATE | | Start date |
| end_date | DATE | | End/graduation date |
| is_current | BOOLEAN | DEFAULT false | Currently attending |
| gpa | VARCHAR(20) | | Grade point average |
| description | TEXT | | Additional details |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

---

### 2.6 Job Profile (Work Experience)

Work/employment history entries for a person.

**API Endpoints:** `CRUD /{agency_slug}/people/{person_id}/job_profiles`

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique job profile identifier |
| person_id | FK | NOT NULL | Associated person |
| company_name | VARCHAR(255) | | Employer name |
| company_id | FK | | Link to Company entity if exists |
| title | VARCHAR(255) | | Job title held |
| start_date | DATE | | Employment start date |
| end_date | DATE | | Employment end date |
| is_current | BOOLEAN | DEFAULT false | Currently employed here |
| description | TEXT | | Role description |
| location | VARCHAR(255) | | Work location |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

---

### 2.7 Social Profile

Social media and professional profile links for a person.

**API Endpoints:** `CRUD /{agency_slug}/people/{person_id}/social_profiles`

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique social profile identifier |
| person_id | FK | NOT NULL | Associated person |
| social_profile_type_id | FK | | Type (LinkedIn, GitHub, Twitter, etc.) |
| url | VARCHAR(1024) | NOT NULL | Profile URL |
| username | VARCHAR(255) | | Username/handle |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

---

### 2.8 Resume

Parsed resume/CV files for a person.

**API Endpoints:** `POST/DELETE /{agency_slug}/people/{person_id}/resumes`, download endpoint available

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique resume identifier |
| person_id | FK | NOT NULL | Associated person |
| file_name | VARCHAR(255) | NOT NULL | Original file name |
| file_type | VARCHAR(100) | | MIME type |
| file_url | VARCHAR(1024) | | Storage URL/path |
| is_primary | BOOLEAN | DEFAULT false | Primary resume |
| parsed_data | JSON | | AI-extracted resume data |
| uploaded_by_id | FK | | User who uploaded |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

---

### 2.9 SMS Opt-In

Tracks SMS consent for a person.

**API Endpoints:** `POST/GET /{agency_slug}/people/{person_id}/sms_opt_ins`

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique opt-in identifier |
| person_id | FK | NOT NULL | Associated person |
| phone_id | FK | | Associated phone number |
| opted_in | BOOLEAN | NOT NULL | Consent status |
| opted_in_at | TIMESTAMP | | When consent was given |
| opted_out_at | TIMESTAMP | | When consent was revoked |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

---

### 2.10 Placement Split

Fee splits across multiple recruiters for a placement.

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique split identifier |
| placement_id | FK | NOT NULL | Parent placement |
| user_id | FK | NOT NULL | Recruiter receiving split |
| split_percentage | DECIMAL | NOT NULL | Percentage of fee |
| split_amount | DECIMAL | | Calculated split amount |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

---

## 3. Junction / Association Entities

### 3.1 Job Candidate (Candidate Pipeline)

Tracks a person's candidacy for a specific job through the hiring pipeline.

**API Endpoints:** `GET/PUT /{agency_slug}/jobs/{job_id}/candidates/{id}`, `POST /{agency_slug}/jobs/{job_id}/apply`

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique candidate record |
| job_id | FK | NOT NULL | Job being applied to |
| person_id | FK | NOT NULL | Candidate (person) |
| workflow_stage_id | FK | | Current pipeline stage |
| status | VARCHAR(50) | | Candidate status within this job |
| applied_at | TIMESTAMP | | Application timestamp |
| source_type_id | FK | | Source of this application |
| rating | DECIMAL | | Candidate rating for this job |
| notes | TEXT | | Candidate-specific notes for this job |
| is_rejected | BOOLEAN | DEFAULT false | Rejection flag |
| rejected_at | TIMESTAMP | | Rejection timestamp |
| rejection_reason | TEXT | | Reason for rejection |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

**Unique Constraint:** (job_id, person_id) - a person can only be a candidate once per job.

---

### 3.2 Job Contact

Links people to jobs in non-candidate roles (hiring manager, HR contact, etc.).

**API Endpoints:** `CRUD /{agency_slug}/jobs/{job_id}/contacts`

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique job contact record |
| job_id | FK | NOT NULL | Associated job |
| person_id | FK | NOT NULL | Contact person |
| job_contact_type_id | FK | | Contact role type (Hiring Manager, etc.) |
| is_primary | BOOLEAN | DEFAULT false | Primary contact flag |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

---

### 3.3 Job Owner

Tracks recruiter/user ownership and roles on a job.

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique record |
| job_id | FK | NOT NULL | Associated job |
| user_id | FK | NOT NULL | Owner user |
| job_owner_type_id | FK | | Ownership role type |
| is_primary | BOOLEAN | DEFAULT false | Primary owner |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

---

### 3.4 Person List Item

Associates people with curated lists.

**API Endpoints:** `CRUD /{agency_slug}/people/{person_id}/list_items`

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique list item record |
| person_id | FK | NOT NULL | Associated person |
| person_list_id | FK | NOT NULL | Target list |
| position | INTEGER | | Order within list |
| added_by_id | FK | | User who added |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

---

### 3.5 Deal Job Link

Links deals to related jobs.

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique record |
| deal_id | FK | NOT NULL | Associated deal |
| job_id | FK | NOT NULL | Linked job |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |

---

### 3.6 Company Person Association

Tracks employment/affiliation relationships between people and companies.

**API Endpoints:** `GET /{agency_slug}/companies/{company_id}/people`

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique record |
| company_id | FK | NOT NULL | Associated company |
| person_id | FK | NOT NULL | Associated person |
| title | VARCHAR(255) | | Person's title at this company |
| is_current | BOOLEAN | DEFAULT true | Current employee |
| start_date | DATE | | Association start |
| end_date | DATE | | Association end |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

---

## 4. Workflow & Pipeline Entities

### 4.1 Workflow (Hiring Pipeline)

Defines the stages candidates move through for jobs.

**API Endpoints:** `GET /{agency_slug}/workflows`

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique workflow identifier |
| agency_id | FK | NOT NULL | Owning agency |
| name | VARCHAR(255) | NOT NULL | Workflow name |
| description | TEXT | | Workflow description |
| is_default | BOOLEAN | DEFAULT false | Default workflow flag |
| is_active | BOOLEAN | DEFAULT true | Active flag |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

---

### 4.2 Workflow Stage

Individual stages within a hiring workflow.

**API Endpoints:** `GET /{agency_slug}/workflow_stages`

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique stage identifier |
| workflow_id | FK | NOT NULL | Parent workflow |
| name | VARCHAR(255) | NOT NULL | Stage name |
| position | INTEGER | NOT NULL | Order in pipeline |
| stage_type | VARCHAR(50) | | Type classification |
| is_terminal | BOOLEAN | DEFAULT false | End stage (Hired, Rejected) |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

---

### 4.3 Deal Workflow (Sales Pipeline)

Defines the stages deals move through in the sales process.

**API Endpoints:** `GET /{agency_slug}/deal_workflows`, `GET /{agency_slug}/deal_workflows/{id}`

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique deal workflow identifier |
| agency_id | FK | NOT NULL | Owning agency |
| name | VARCHAR(255) | NOT NULL | Pipeline name |
| description | TEXT | | Pipeline description |
| is_default | BOOLEAN | DEFAULT false | Default pipeline |
| is_active | BOOLEAN | DEFAULT true | Active flag |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

---

### 4.4 Deal Workflow Stage

Individual stages within a deal/sales pipeline.

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique stage identifier |
| deal_workflow_id | FK | NOT NULL | Parent deal workflow |
| name | VARCHAR(255) | NOT NULL | Stage name (e.g., Prospecting, Negotiation) |
| position | INTEGER | NOT NULL | Order in pipeline |
| win_probability | DECIMAL | | Default win probability percentage |
| is_terminal | BOOLEAN | DEFAULT false | Terminal stage (Won/Lost) |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

---

## 5. Communication Entities

### 5.1 Person Event (Activity)

Activities, meetings, calls, notes, and interactions logged against a person.

**API Endpoints:** `CRUD /{agency_slug}/person_events`

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique event identifier |
| agency_id | FK | NOT NULL | Owning agency |
| person_id | FK | NOT NULL | Associated person |
| activity_type_id | FK | | Activity type reference |
| subject | VARCHAR(255) | | Event subject/title |
| description | TEXT | | Event details/body |
| event_date | TIMESTAMP | | When the event occurred |
| duration_minutes | INTEGER | | Duration of event |
| job_id | FK | | Related job (if applicable) |
| user_id | FK | | User who logged the event |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

---

### 5.2 Deal Event

Activities and events logged against a deal.

**API Endpoints:** `POST /{agency_slug}/deals/{deal_id}/events`

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique event identifier |
| deal_id | FK | NOT NULL | Associated deal |
| activity_type_id | FK | | Activity type reference |
| subject | VARCHAR(255) | | Event subject |
| description | TEXT | | Event details |
| event_date | TIMESTAMP | | When the event occurred |
| user_id | FK | | User who logged the event |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

---

### 5.3 SMS Message

SMS communication records.

**API Endpoints:** `POST/GET /{agency_slug}/sms`, `GET /{agency_slug}/sms/{id}`

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique SMS identifier |
| agency_id | FK | NOT NULL | Owning agency |
| person_id | FK | NOT NULL | Recipient person |
| phone_id | FK | | Target phone number |
| sender_id | FK | | Sending user |
| body | TEXT | NOT NULL | Message content |
| direction | VARCHAR(20) | | inbound/outbound |
| status | VARCHAR(50) | | Sent, Delivered, Failed, etc. |
| sent_at | TIMESTAMP | | When sent |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

---

### 5.4 Email Tracking

Email engagement tracking data.

**API Endpoints:** `GET /{agency_slug}/email_tracking`

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique tracking identifier |
| agency_id | FK | NOT NULL | Owning agency |
| person_id | FK | | Associated person |
| email_address | VARCHAR(255) | | Target email |
| subject | VARCHAR(500) | | Email subject |
| sender_id | FK | | Sending user |
| opened | BOOLEAN | DEFAULT false | Open tracked |
| opened_at | TIMESTAMP | | First open timestamp |
| open_count | INTEGER | DEFAULT 0 | Total opens |
| clicked | BOOLEAN | DEFAULT false | Link click tracked |
| clicked_at | TIMESTAMP | | First click timestamp |
| click_count | INTEGER | DEFAULT 0 | Total clicks |
| sent_at | TIMESTAMP | | When sent |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

---

### 5.5 Schedule Item

Calendar events and scheduled activities.

**API Endpoints:** `GET /{agency_slug}/schedule_items`, `GET /{agency_slug}/schedule_items/{id}`

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique schedule item identifier |
| agency_id | FK | NOT NULL | Owning agency |
| title | VARCHAR(255) | NOT NULL | Schedule item title |
| description | TEXT | | Details |
| start_time | TIMESTAMP | NOT NULL | Start date/time |
| end_time | TIMESTAMP | | End date/time |
| is_all_day | BOOLEAN | DEFAULT false | All-day event |
| person_id | FK | | Associated person |
| job_id | FK | | Associated job |
| user_id | FK | | Assigned user |
| status | VARCHAR(50) | | Not Started, Completed, etc. |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

---

## 6. Reference / Lookup Tables

All reference tables follow the same basic structure unless noted. These are read-only through the API (with the exception of Source Types which support CRUD).

### Standard Lookup Table Structure

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique identifier |
| name | VARCHAR(255) | NOT NULL, UNIQUE | Display name |
| description | TEXT | | Optional description |
| is_active | BOOLEAN | DEFAULT true | Active/enabled flag |
| sort_order | INTEGER | | Display ordering |

### 6.1 Complete Reference Table List

| Table Name | API Endpoint | Description |
|------------|-------------|-------------|
| activity_types | `GET /activity_types` | Meeting, Call, Note, Email, etc. |
| address_types | `GET /address_types` | Home, Work, Mailing, etc. |
| bonus_payment_types | `GET /bonus_payment_types` | Sign-on, Retention, Performance, etc. |
| bonus_types | `GET /bonus_types` | Flat, Percentage, etc. |
| company_global_statuses | `GET /company_global_statuses` | Active Client, Prospect, etc. |
| company_types | `GET /company_types` | Client, Prospect, Vendor, etc. |
| compensation_types | `GET /compensation_types` | Annual Salary, Hourly, Contract, etc. |
| countries | `GET /countries` | ISO country list |
| states | `GET /countries/{id}/states` | States/provinces by country |
| cities | `GET /countries/{id}/states/{id}/cities` | Cities by state |
| currencies | `GET /currencies` | USD, EUR, GBP, etc. |
| disability_statuses | `GET /disability_statuses` | Disability disclosure options |
| diversity_types | `GET /diversity_types` | Diversity classifications |
| education_types | `GET /education_types` | High School, Bachelor's, Master's, PhD, etc. |
| email_types | `GET /email_types` | Personal, Work, Other, etc. |
| ethnicities | `GET /ethnicities` | Ethnicity classifications |
| equity_types | `GET /equity_types` | Stock Options, RSU, etc. |
| fee_types | `GET /fee_types` | Contingency, Retained, Flat Fee, etc. |
| genders | `GET /genders` | Gender options |
| job_categories | `GET /job_categories` | Job category tags |
| job_contact_types | `GET /job_contact_types` | Hiring Manager, HR, Interviewer, etc. |
| job_owner_types | `GET /job_owner_types` | Primary Recruiter, Account Manager, etc. |
| job_statuses | `GET /job_statuses` | Active, Open, Closed, Filled, On Hold, etc. |
| job_types | `GET /job_types` | Full-Time, Part-Time, Contract, Temp, etc. |
| person_global_statuses | `GET /person_global_statuses` | Available, Employed, Open to Opportunities, etc. |
| person_lists | `GET /person_lists` | User-created curated lists |
| person_types | `GET /person_types` | Candidate, Contact, Lead, etc. |
| phone_types | `GET /phone_types` | Mobile, Work, Home, Fax, etc. |
| pronouns | `GET /pronouns` | He/Him, She/Her, They/Them, etc. |
| question_types | `GET /question_types` | Types for form questions |
| scorecard_recommendation_types | `GET /scorecards/scorecard_recommendation_types` | Strong Hire, Hire, No Hire, Strong No Hire |
| scorecard_types | `GET /scorecards/scorecard_types` | Scorecard classifications |
| scorecard_visibility_types | `GET /scorecards/scorecard_visibility_types` | Private, Team, All, etc. |
| seniority_levels | `GET /seniority_levels` | Entry, Mid, Senior, Director, VP, C-Level |
| social_profile_types | `GET /social_profile_types` | LinkedIn, GitHub, Twitter, etc. |
| source_types | `CRUD /source_types` | Job Board, Referral, Direct, LinkedIn, etc. |
| veteran_statuses | `GET /veteran_statuses` | Veteran disclosure options |

---

### 6.2 Dynamic Fields

Custom/dynamic fields extend core entities with agency-specific data.

**API Endpoints:** `GET /{agency_slug}/dynamic_fields`, `GET /{agency_slug}/dynamic_fields/{id}`, `CRUD /{agency_slug}/dynamic_fields/{id}/hierarchies`

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique dynamic field identifier |
| agency_id | FK | NOT NULL | Owning agency |
| item_type | VARCHAR(50) | NOT NULL | Entity this field applies to (Person, Company, Job, etc.) |
| field_type | VARCHAR(50) | NOT NULL | Data type (Text, Number, Date, Hierarchy, Year rollup) |
| name | VARCHAR(255) | NOT NULL | Field label |
| is_required | BOOLEAN | DEFAULT false | Required field flag |
| min_length | INTEGER | | Minimum character length |
| options | JSON | | Options for select/hierarchy fields |
| sort_order | INTEGER | | Display order |
| is_active | BOOLEAN | DEFAULT true | Active flag |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

### 6.2.1 Dynamic Field Hierarchy

For hierarchy-type dynamic fields, supports nested option trees.

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID/Integer | PK | Unique hierarchy node |
| dynamic_field_id | FK | NOT NULL | Parent dynamic field |
| parent_id | FK | | Parent node (NULL for root) |
| name | VARCHAR(255) | NOT NULL | Node label |
| sort_order | INTEGER | | Display order |
| created_at | TIMESTAMP | NOT NULL | Record creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

---

### 6.3 Geographic Hierarchy

| Table | Fields | Description |
|-------|--------|-------------|
| **countries** | id, name, code (ISO 3166-1), is_active | Country list |
| **states** | id, country_id (FK), name, code, is_active | States/Provinces |
| **cities** | id, state_id (FK), country_id (FK), name, is_active | Cities |

---

## 7. Entity Relationship Diagram (ERD) Summary

```
                          ┌──────────┐
                          │  Agency   │
                          └────┬─────┘
                               │ owns all data
           ┌───────────────────┼───────────────────┐
           │                   │                   │
      ┌────▼────┐        ┌────▼────┐         ┌────▼───┐
      │  Person  │◄──────►│ Company │◄────────│  User  │
      └────┬────┘  works  └────┬────┘ manages └────┬───┘
           │       at          │                   │
    ┌──────┼──────┐      ┌─────┼─────┐            │
    │      │      │      │     │     │            │
    │  ┌───▼──┐   │   ┌──▼──┐  │  ┌──▼──┐        │
    │  │Emails│   │   │Addr │  │  │Email│        │
    │  └──────┘   │   └─────┘  │  └─────┘        │
    │  ┌───▼──┐   │   ┌──▼──┐  │  ┌──▼──┐        │
    │  │Phones│   │   │Phone│  │  │Docs │        │
    │  └──────┘   │   └─────┘  │  └─────┘        │
    │  ┌───▼──┐   │            │                  │
    │  │Resumes│  │            │                  │
    │  └──────┘   │            │                  │
    │  ┌───▼────┐ │            │                  │
    │  │EduProf │ │            │                  │
    │  └────────┘ │            │                  │
    │  ┌───▼────┐ │            │                  │
    │  │JobProf │ │            │                  │
    │  └────────┘ │            │                  │
    │  ┌───▼──────┐            │                  │
    │  │SocialProf│            │                  │
    │  └──────────┘            │                  │
    │                          │                  │
    │    ┌─────────────────────▼──────┐           │
    │    │           Job              │           │
    │    │  (company_id, workflow_id) │           │
    │    └─────┬──────────┬───────┬──┘           │
    │          │          │       │               │
    │   ┌──────▼────┐  ┌──▼───┐ ┌▼────────┐     │
    │   │ Candidate  │  │ Docs │ │Contacts │     │
    │   │(person_id) │  └──────┘ └─────────┘     │
    │   └──────┬─────┘                            │
    │          │                                  │
    │   ┌──────▼─────┐                            │
    │   │ Placement   │                           │
    │   │(person,job, │                           │
    │   │ company)    │                           │
    │   └──────┬──────┘                           │
    │          │                                  │
    │   ┌──────▼────────┐                         │
    │   │PlacementSplit │                         │
    │   │(user_id)      │─────────────────────────┘
    │   └───────────────┘
    │
    │          ┌───────────┐
    │          │   Deal    │
    │          │(company,  │
    │          │ workflow)  │
    │          └─────┬─────┘
    │                │
    │         ┌──────▼──────┐
    │         │ Deal Event  │
    │         └─────────────┘
    │
    ├──────►┌──────────────┐
    │       │ Person Event  │
    │       │ (Activity)    │
    │       └───────┬──────┘
    │               │
    │        ┌──────▼──────┐
    │        │  Event Docs  │
    │        └─────────────┘
    │
    ├──────►┌──────────────┐
    │       │  Scorecard    │
    │       └──────────────┘
    │
    ├──────►┌──────────────┐
    │       │  SMS Message  │
    │       └──────────────┘
    │
    └──────►┌──────────────┐
            │ SMS Opt-In    │
            └──────────────┘


    ┌──────────────────────────┐
    │   Workflow / Pipeline    │
    │                          │
    │  Workflow ──► Stages     │  (Hiring)
    │  DealWorkflow ──► Stages │  (Sales)
    └──────────────────────────┘

    ┌──────────────────────────┐
    │  30+ Reference/Lookup    │
    │  Tables (Section 6)      │
    └──────────────────────────┘
```

### Key Relationships Summary

| Relationship | Type | Description |
|-------------|------|-------------|
| Agency → all entities | 1:N | Multi-tenant scoping |
| Person ↔ Company | M:N | Via company_person association or job_profiles |
| Person → Emails, Phones, Addresses | 1:N | Multiple contact methods |
| Person → Education Profiles | 1:N | Educational history |
| Person → Job Profiles | 1:N | Work history |
| Person → Social Profiles | 1:N | Social media links |
| Person → Resumes | 1:N | Resume/CV files |
| Person → Documents | 1:N | Polymorphic attachments |
| Company → Addresses, Emails, Phones | 1:N | Company contact info |
| Company → Jobs | 1:N | Jobs belong to a company |
| Company → People | 1:N | Employees/contacts at company |
| Job → Candidates (Person) | M:N | Via job_candidate junction |
| Job → Contacts (Person) | M:N | Via job_contact junction |
| Job → Documents | 1:N | Job-related documents |
| Job → Workflow | N:1 | Hiring pipeline |
| Candidate → Workflow Stage | N:1 | Current pipeline position |
| Placement → Person, Job, Company | N:1 each | Successful hire record |
| Placement → Placement Splits | 1:N | Fee distribution |
| Deal → Company | N:1 | Client deal |
| Deal → Deal Workflow | N:1 | Sales pipeline |
| Deal → Deal Events | 1:N | Activity history |
| Deal ↔ Job | M:N | Via deal_job_link |
| Person → Person Events | 1:N | Activity/interaction log |
| Person → Scorecards | 1:N | Evaluations |
| Person → SMS Messages | 1:N | Text communication |
| Scorecard → Scorecard Template | N:1 | Template reference |
| Dynamic Field → Entity Type | Polymorphic | Custom fields per entity |

---

## 8. Implementation Phases

### Phase 1: Foundation (Core Schema)
1. Create `Agency` and `User` tables
2. Create all reference/lookup tables (Section 6)
3. Create geographic hierarchy (countries, states, cities)
4. Create `Dynamic Field` and `Dynamic Field Hierarchy` tables
5. Set up multi-tenant RLS (Row-Level Security) policies on agency_id

### Phase 2: Core Entities
1. Create `Person` table with all FK relationships to reference tables
2. Create `Company` table
3. Create all Person sub-resources: Emails, Phones, Addresses, Education Profiles, Job Profiles, Social Profiles, Resumes, SMS Opt-Ins, Documents
4. Create Company sub-resources: Emails, Phones, Addresses, Documents
5. Create Company-Person association table

### Phase 3: Jobs & Hiring Pipeline
1. Create `Workflow` and `Workflow Stage` tables
2. Create `Job` table with FK to Company and Workflow
3. Create `Job Candidate` junction table (Person ↔ Job)
4. Create `Job Contact` junction table
5. Create `Job Owner` table
6. Create Job Documents

### Phase 4: Placements
1. Create `Placement` table linking Person, Job, Company
2. Create `Placement Split` table

### Phase 5: Sales Pipeline (Deals)
1. Create `Deal Workflow` and `Deal Workflow Stage` tables
2. Create `Deal` table
3. Create `Deal Event` table
4. Create `Deal Job Link` junction table

### Phase 6: Communication & Activity
1. Create `Person Event` table
2. Create Person Event Documents
3. Create `SMS Message` table
4. Create `Email Tracking` table
5. Create `Schedule Item` table

### Phase 7: Evaluation & Forms
1. Create `Scorecard Template` table
2. Create `Scorecard` table
3. Create `Form` table

### Phase 8: Webhooks & Integration
1. Create `Webhook` configuration table
2. Create webhook event log table
3. Create `Merge` audit log table (for tracking entity merges)

---

## 9. Migration & Data Integrity Considerations

### 9.1 Data Type Decisions
- **Primary Keys:** Use UUIDs for distributed systems or auto-incrementing integers for simplicity. Loxo uses integer IDs in their API.
- **Timestamps:** Use `TIMESTAMP WITH TIME ZONE` for all date/time fields.
- **Money/Currency:** Use `DECIMAL(19,4)` for all monetary values. Always pair with a `currency_id` FK.
- **Custom Fields:** Store as `JSONB` (PostgreSQL) for flexibility and indexing.

### 9.2 Indexing Strategy
- Index all FK columns
- Composite index on `(agency_id, id)` for tenant-scoped queries
- Index on `email.address` for person lookup by email
- Index on `person.last_name, person.first_name` for name searches
- Index on `job.job_status_id` for filtering active jobs
- Full-text search indexes on Person name, Company name, Job description

### 9.3 Soft Delete & Merge Handling
- Use `is_archived` flag for soft deletes (not hard deletes)
- `merged_into_id` self-referential FK on Person, Company, Job for merge tracking
- Maintain a `merges` audit table (`GET /{agency_slug}/merges`)

### 9.4 Polymorphic Association Strategy
- **Option A (Recommended):** Use separate association tables per parent type (e.g., `person_emails`, `company_emails`)
- **Option B:** Use polymorphic columns (`emailable_type`, `emailable_id`) - simpler but loses FK integrity

### 9.5 Multi-Tenancy
- All tables must include `agency_id` FK
- Enforce tenant isolation via Row-Level Security (RLS) or application-level filtering
- API routes are scoped by `{agency_slug}`

### 9.6 Webhook Event Types
The following entity/action combinations are supported for webhooks:
- **Item Types:** candidate, company, deal, job, person, person_education_profile, person_event, person_job_profile, placement, placement_split
- **Actions:** create, update, destroy

---

## Appendix: API Endpoint Quick Reference

| Entity | Create | List | Show | Update | Delete | Merge |
|--------|--------|------|------|--------|--------|-------|
| Person | POST | GET | GET /{id} | PUT /{id} | - | POST /{id}/merge |
| Company | POST | GET | GET /{id} | PUT /{id} | - | POST /{id}/merge |
| Job | POST | GET | GET /{id} | PUT /{id} | DELETE /{id} | POST /{id}/merge |
| Deal | POST | GET | GET /{id} | PUT /{id} | - | - |
| Placement | POST | GET | GET /{id} | PUT /{id} | DELETE /{id} | - |
| Scorecard | POST | GET | GET /{id} | PUT /{id} | DELETE /{id} | - |
| Form | POST | GET | GET /{id} | PUT /{id} | DELETE /{id} | - |
| Person Event | POST | GET | GET /{id} | PUT /{id} | DELETE /{id} | - |
| SMS | POST | GET | GET /{id} | - | - | - |
| Webhook | POST | GET | GET /{id} | PUT /{id} | DELETE /{id} | - |

---

*Plan generated from [Loxo API Reference](https://loxo.readme.io/reference/loxo-api) and [Loxo Help Center](https://help.loxo.co/en/articles/446640-loxo-s-open-api) on 2026-02-09.*
