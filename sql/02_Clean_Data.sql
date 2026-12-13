SELECT
    number,
    incident_state,
    CONVERT(int, reassignment_count) AS reassignment_count,
    CONVERT(int, reopen_count)       AS reopen_count,
    CONVERT(int, sys_mod_count)      AS sys_mod_count,
    CASE WHEN made_sla = 'true' THEN 1 ELSE 0 END AS made_sla,
    CONVERT(datetime, NULLIF(opened_at, '?'), 103)     AS opened_at,
    CONVERT(datetime, NULLIF(sys_updated_at, '?'), 103) AS sys_updated_at,
    CONVERT(datetime, NULLIF(resolved_at, '?'), 103)   AS resolved_at,
    CONVERT(datetime, NULLIF(closed_at, '?'), 103)     AS closed_at,
    NULLIF(category, '?')         AS category,
    NULLIF(subcategory, '?')      AS subcategory,
    NULLIF(priority, '?')         AS priority,
    NULLIF(impact, '?')           AS impact,
    NULLIF(urgency, '?')          AS urgency,
    NULLIF(assignment_group, '?') AS assignment_group
INTO incident_events_clean
FROM incident_raw;

SELECT COUNT(*) AS total_rows
FROM incident_events_clean;

SELECT MIN(opened_at) AS earliest, MAX(opened_at) AS latest
FROM incident_events_clean;

SELECT TOP 10 *
FROM incident_events_clean;

SELECT
    number,
    MAX(sys_mod_count) AS last_mod
INTO incident_last_mod
FROM incident_events_clean
GROUP BY number;

SELECT COUNT(*) AS total_incidents
FROM incident_last_mod;

SELECT DISTINCT e.*
INTO incident_final
FROM incident_events_clean e
JOIN incident_last_mod m
    ON e.number = m.number
   AND e.sys_mod_count = m.last_mod;

SELECT COUNT(*) AS total_rows
FROM incident_final;

SELECT COUNT(DISTINCT number) AS total_incidents
FROM incident_final;

SELECT incident_state, COUNT(*) AS how_many
FROM incident_final
GROUP BY incident_state
ORDER BY how_many DESC;

SELECT *
FROM incident_final
WHERE number IN (
    SELECT number
    FROM incident_final
    GROUP BY number
    HAVING COUNT(*) > 1
);

-- INC0000135 had both an Active and a Closed row with the same sys_mod_count; keep Closed
DELETE FROM incident_final
WHERE incident_state = 'Active'
  AND number IN (
      SELECT number
      FROM incident_final
      WHERE incident_state = 'Closed'
  );

SELECT COUNT(*) AS total_rows, COUNT(DISTINCT number) AS total_incidents
FROM incident_final;

