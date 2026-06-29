-- =============================================================================
-- Healthcare Patient Readmission Analysis
-- File: 01_schema.sql
-- Purpose: Database and core table definition (Diabetes 130-US Hospitals)
-- =============================================================================

CREATE DATABASE IF NOT EXISTS healthcare_readmission_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE healthcare_readmission_db;

-- -----------------------------------------------------------------------------
-- Table: patient_readmission
-- One row per hospital encounter; target column: readmitted (NO, <30, >30)
-- -----------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS patient_readmission (
    encounter_id                BIGINT          NOT NULL,
    patient_nbr                 BIGINT          NOT NULL,
    race                        VARCHAR(50)     NULL,
    gender                      VARCHAR(20)     NULL,
    age                         VARCHAR(15)     NULL,
    weight                      VARCHAR(10)     NULL,
    admission_type_id           INT             NULL,
    discharge_disposition_id    INT             NULL,
    admission_source_id         INT             NULL,
    time_in_hospital            INT             NULL,
    payer_code                  VARCHAR(10)     NULL,
    medical_specialty           VARCHAR(100)    NULL,
    primary_diagnosis_code      VARCHAR(20)     NULL,
    other_diagnosis_codes       VARCHAR(255)    NULL,
    number_outpatient           INT             NULL,
    number_inpatient            INT             NULL,
    number_emergency            INT             NULL,
    num_lab_procedures          INT             NULL,
    number_diagnoses            INT             NULL,
    num_medications             INT             NULL,
    num_procedures              INT             NULL,
    ndc_code                    VARCHAR(50)     NULL,
    max_glu_serum               VARCHAR(20)     NULL,
    a1cresult                   VARCHAR(20)     NULL,
    change                      VARCHAR(10)     NULL,
    readmitted                  VARCHAR(10)     NULL,
    PRIMARY KEY (encounter_id),
    INDEX idx_readmitted (readmitted),
    INDEX idx_age (age),
    INDEX idx_primary_diagnosis (primary_diagnosis_code),
    INDEX idx_medical_specialty (medical_specialty),
    INDEX idx_time_in_hospital (time_in_hospital)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;
