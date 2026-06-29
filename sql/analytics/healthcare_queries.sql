-- =============================================================================
-- Healthcare Patient Readmission Analysis
-- File: analytics/healthcare_queries.sql
-- Purpose: 12 core SQL analytics queries (run after data load)
-- Database: healthcare_readmission_db | Table: patient_readmission
-- =============================================================================

USE healthcare_readmission_db;


-- =============================================================================
-- SECTION A: READMISSION RATE (Queries 1–3)
-- =============================================================================

-- Query 1: Overall readmission distribution
SELECT
    readmitted,
    COUNT(*) AS encounter_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_of_total
FROM patient_readmission
GROUP BY readmitted
ORDER BY encounter_count DESC;


-- Query 2: 30-day readmission rate (primary clinical KPI)
SELECT
    COUNT(*) AS total_encounters,
    SUM(CASE WHEN readmitted = '<30' THEN 1 ELSE 0 END) AS readmit_within_30_days,
    ROUND(
        SUM(CASE WHEN readmitted = '<30' THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS readmit_30_day_rate_pct
FROM patient_readmission;


-- Query 3: Any readmission rate (within or after 30 days)
SELECT
    COUNT(*) AS total_encounters,
    SUM(CASE WHEN readmitted IN ('<30', '>30') THEN 1 ELSE 0 END) AS any_readmission_count,
    ROUND(
        SUM(CASE WHEN readmitted IN ('<30', '>30') THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS any_readmission_rate_pct
FROM patient_readmission;


-- =============================================================================
-- SECTION B: AGE GROUP ANALYSIS (Queries 4–5)
-- =============================================================================

-- Query 4: Encounter volume by age group
SELECT
    age AS age_group,
    COUNT(*) AS encounter_count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM patient_readmission), 2) AS pct_of_total
FROM patient_readmission
GROUP BY age
ORDER BY age;


-- Query 5: 30-day readmission rate by age group
SELECT
    age AS age_group,
    COUNT(*) AS total_encounters,
    SUM(CASE WHEN readmitted = '<30' THEN 1 ELSE 0 END) AS readmit_30_day_count,
    ROUND(
        SUM(CASE WHEN readmitted = '<30' THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS readmit_30_day_rate_pct
FROM patient_readmission
GROUP BY age
ORDER BY readmit_30_day_rate_pct DESC;


-- =============================================================================
-- SECTION C: DIAGNOSIS TRENDS (Queries 6–8)
-- =============================================================================

-- Query 6: Top 15 primary diagnosis codes by encounter volume
SELECT
    primary_diagnosis_code,
    COUNT(*) AS encounter_count
FROM patient_readmission
WHERE primary_diagnosis_code IS NOT NULL
  AND primary_diagnosis_code <> ''
  AND primary_diagnosis_code <> '?'
GROUP BY primary_diagnosis_code
ORDER BY encounter_count DESC
LIMIT 15;


-- Query 7: 30-day readmission rate for top 15 diagnoses
WITH top_diagnoses AS (
    SELECT primary_diagnosis_code
    FROM patient_readmission
    WHERE primary_diagnosis_code IS NOT NULL
      AND primary_diagnosis_code <> ''
      AND primary_diagnosis_code <> '?'
    GROUP BY primary_diagnosis_code
    ORDER BY COUNT(*) DESC
    LIMIT 15
)
SELECT
    p.primary_diagnosis_code,
    COUNT(*) AS total_encounters,
    SUM(CASE WHEN p.readmitted = '<30' THEN 1 ELSE 0 END) AS readmit_30_day_count,
    ROUND(
        SUM(CASE WHEN p.readmitted = '<30' THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS readmit_30_day_rate_pct
FROM patient_readmission p
INNER JOIN top_diagnoses t
    ON p.primary_diagnosis_code = t.primary_diagnosis_code
GROUP BY p.primary_diagnosis_code
ORDER BY readmit_30_day_rate_pct DESC;


-- Query 8: Clinical complexity by readmission status (diagnoses & medications)
SELECT
    readmitted,
    ROUND(AVG(number_diagnoses), 2) AS avg_diagnosis_count,
    ROUND(AVG(num_medications), 2) AS avg_medications,
    COUNT(*) AS encounters
FROM patient_readmission
GROUP BY readmitted
ORDER BY FIELD(readmitted, '<30', '>30', 'NO');


-- =============================================================================
-- SECTION D: LENGTH OF STAY (Queries 9–10)
-- =============================================================================

-- Query 9: Average length of stay by readmission status
SELECT
    readmitted,
    ROUND(AVG(time_in_hospital), 2) AS avg_length_of_stay_days,
    MIN(time_in_hospital) AS min_stay_days,
    MAX(time_in_hospital) AS max_stay_days,
    COUNT(*) AS encounters
FROM patient_readmission
GROUP BY readmitted
ORDER BY avg_length_of_stay_days DESC;


-- Query 10: Length-of-stay bands vs 30-day readmission rate
SELECT
    CASE
        WHEN time_in_hospital <= 3 THEN '1-3 days'
        WHEN time_in_hospital BETWEEN 4 AND 7 THEN '4-7 days'
        WHEN time_in_hospital BETWEEN 8 AND 14 THEN '8-14 days'
        ELSE '15+ days'
    END AS stay_band,
    COUNT(*) AS total_encounters,
    SUM(CASE WHEN readmitted = '<30' THEN 1 ELSE 0 END) AS readmit_30_day_count,
    ROUND(
        SUM(CASE WHEN readmitted = '<30' THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS readmit_30_day_rate_pct
FROM patient_readmission
GROUP BY stay_band
ORDER BY FIELD(stay_band, '1-3 days', '4-7 days', '8-14 days', '15+ days');


-- =============================================================================
-- SECTION E: HOSPITAL INSIGHTS (Queries 11–12)
-- =============================================================================

-- Query 11: Prior inpatient utilization vs 30-day readmission
SELECT
    CASE
        WHEN number_inpatient >= 2 THEN 'High prior inpatient (2+)'
        WHEN number_inpatient = 1 THEN 'One prior inpatient'
        ELSE 'No prior inpatient'
    END AS prior_inpatient_use,
    COUNT(*) AS total_encounters,
    ROUND(
        SUM(CASE WHEN readmitted = '<30' THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS readmit_30_day_rate_pct
FROM patient_readmission
GROUP BY prior_inpatient_use
ORDER BY readmit_30_day_rate_pct DESC;


-- Query 12: Top medical specialties by 30-day readmission rate (min 500 encounters)
SELECT
    medical_specialty,
    COUNT(*) AS total_encounters,
    SUM(CASE WHEN readmitted = '<30' THEN 1 ELSE 0 END) AS readmit_30_day_count,
    ROUND(
        SUM(CASE WHEN readmitted = '<30' THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS readmit_30_day_rate_pct
FROM patient_readmission
WHERE medical_specialty IS NOT NULL
  AND medical_specialty <> ''
  AND medical_specialty <> '?'
GROUP BY medical_specialty
HAVING COUNT(*) >= 500
ORDER BY readmit_30_day_rate_pct DESC
LIMIT 10;
