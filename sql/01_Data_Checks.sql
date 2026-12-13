-- 01_Data_Checks.sql
-- Purpose: confirm the raw data loaded correctly and test the date conversion.
-- incident_raw was created with the SSMS Import Flat File wizard (all columns as nvarchar).

-- 1. Row counts (expected: 141,712 rows and 24,918 incidents)
SELECT COUNT(*) AS total_rows
FROM incident_raw;

SELECT COUNT(DISTINCT number) AS total_incidents
FROM incident_raw;

-- 2. Look at the first rows
SELECT TOP 20 *
FROM incident_raw;

-- 3. Date format check: a first part above 12 means the format is day/month/year
SELECT TOP 10 opened_at
FROM incident_raw
WHERE LEFT(opened_at, 2) BETWEEN '13' AND '31';

-- 4. Test the date conversion (103 = day/month/year)
SELECT TOP 10
    opened_at,
    CONVERT(datetime, opened_at, 103) AS opened_at_converted
FROM incident_raw;

SELECT TOP 10
    resolved_at,
    CASE WHEN resolved_at = '?' THEN NULL
         ELSE CONVERT(datetime, resolved_at, 103)
    END AS resolved_at_converted
FROM incident_raw;

-- 5. Count missing values (? means unknown). These are rows, not incidents.
SELECT
    SUM(CASE WHEN opened_at = '?' THEN 1 ELSE 0 END) AS opened_at_missing,
    SUM(CASE WHEN resolved_at = '?' THEN 1 ELSE 0 END) AS resolved_at_missing,
    SUM(CASE WHEN category = '?' THEN 1 ELSE 0 END) AS category_missing,
    SUM(CASE WHEN assignment_group = '?' THEN 1 ELSE 0 END) AS group_missing
FROM incident_raw;