SELECT
    number,
    incident_state,
    category,
    subcategory,
    priority,
    assignment_group,
    reassignment_count,
    reopen_count,
    opened_at,
    resolved_at,
    closed_at,
    made_sla,

    CASE WHEN made_sla = 0 THEN 1 ELSE 0 END AS sla_breached,

    DATEDIFF(minute, opened_at, resolved_at) / 60.0 AS resolution_hours,

    CASE
        WHEN reassignment_count = 0 THEN '0'
        WHEN reassignment_count <= 2 THEN '1-2'
        ELSE '3+'
    END AS reassign_bucket,

    CASE WHEN reopen_count > 0 THEN 1 ELSE 0 END AS was_reopened
INTO incident_analysis
FROM incident_final;

SELECT COUNT(*) AS total_rows
FROM incident_analysis;

SELECT
    COUNT(*) AS total_incidents,
    SUM(sla_breached) AS breached,
    ROUND(100.0 * SUM(sla_breached) / COUNT(*),1) AS breach_percent
FROM incident_analysis;

SELECT COUNT(*) AS negative_times
FROM incident_analysis
WHERE resolution_hours < 0;

SELECT TOP 10 *
FROM incident_analysis;

SELECT
    priority,
    COUNT(*) AS total_incidents,
    SUM(sla_breached) AS breached,
    ROUND(100.0 * SUM(sla_breached) / COUNT(*), 1) AS breach_percent,
    ROUND(AVG(resolution_hours), 1) AS avg_resolution_hours
FROM incident_analysis
GROUP BY priority
ORDER BY priority;

SELECT
    reassign_bucket,
    COUNT(*) AS total_incidents,
    SUM(sla_breached) AS breached,
    ROUND(100.0 * SUM(sla_breached) / COUNT(*), 1) AS breach_percent,
    ROUND(AVG(resolution_hours), 1) AS avg_resolution_hours
FROM incident_analysis
GROUP BY reassign_bucket
ORDER BY reassign_bucket;

SELECT
    was_reopened,
    COUNT(*) AS total_incidents,
    SUM(sla_breached) AS breached,
    ROUND(100.0 * SUM(sla_breached) / COUNT(*), 1) AS breach_percent
FROM incident_analysis
GROUP BY was_reopened
ORDER BY was_reopened;

SELECT TOP 10
    category,
    COUNT(*) AS total_incidents,
    SUM(sla_breached) AS breached,
    ROUND(100.0 * SUM(sla_breached) / COUNT(*), 1) AS breach_percent
FROM incident_analysis
WHERE category IS NOT NULL
GROUP BY category
HAVING COUNT(*) >= 50
ORDER BY breached DESC;

SELECT
    COUNT(*) AS total_incidents,
    SUM(CASE WHEN assignment_group IS NULL THEN 1 ELSE 0 END) AS missing_group
FROM incident_analysis;

SELECT TOP 10
    assignment_group,
    COUNT(*) AS total_incidents,
    SUM(sla_breached) AS breached,
    ROUND(100.0 * SUM(sla_breached) / COUNT(*), 1) AS breach_percent
FROM incident_analysis
WHERE assignment_group IS NOT NULL
GROUP BY assignment_group
HAVING COUNT(*) >= 50
ORDER BY breached DESC;

SELECT TOP 10
    category,
    COUNT(*) AS total_incidents,
    SUM(sla_breached) AS breached,
    ROUND(100.0 * SUM(sla_breached) / COUNT(*), 1) AS breach_percent
FROM incident_analysis
WHERE category IS NOT NULL
GROUP BY category
HAVING COUNT(*) >= 50
ORDER BY breach_percent DESC;

SELECT TOP 10
    assignment_group,
    COUNT(*) AS total_incidents,
    SUM(sla_breached) AS breached,
    ROUND(100.0 * SUM(sla_breached) / COUNT(*), 1) AS breach_percent
FROM incident_analysis
WHERE assignment_group IS NOT NULL
GROUP BY assignment_group
HAVING COUNT(*) >= 50
ORDER BY breach_percent DESC;

SELECT
    COUNT(*) AS incidents,
    SUM(sla_breached) AS breached,
    ROUND(100.0 * SUM(sla_breached) / COUNT(*), 1) AS breach_percent
FROM incident_analysis
WHERE assignment_group IS NULL;

SELECT
    number,
    sys_mod_count,
    incident_state,
    sys_updated_at,
    LAG(incident_state) OVER (PARTITION BY number ORDER BY sys_mod_count, sys_updated_at) AS previous_state,
    LAG(sys_updated_at) OVER (PARTITION BY number ORDER BY sys_mod_count, sys_updated_at) AS previous_update_time
FROM incident_events_clean
WHERE number = 'INC0016197'
ORDER BY sys_mod_count, sys_updated_at;

SELECT
    number,
    sys_mod_count,
    incident_state,
    sys_updated_at,
    LAG(incident_state) OVER (PARTITION BY number ORDER BY sys_mod_count, sys_updated_at) AS previous_state,
    LAG(sys_updated_at) OVER (PARTITION BY number ORDER BY sys_mod_count, sys_updated_at) AS previous_update_time
INTO state_changes
FROM incident_events_clean;

SELECT COUNT(*) AS total_rows
FROM state_changes;

SELECT
    previous_state,
    COUNT(*) AS number_of_changes,
    ROUND(SUM(DATEDIFF(minute, previous_update_time, sys_updated_at)) / 60.0, 1) AS total_hours,
    ROUND(SUM(DATEDIFF(minute, previous_update_time, sys_updated_at)) / 60.0 / 24918.0, 1) AS hours_per_incident
FROM state_changes
WHERE previous_state IS NOT NULL
  AND previous_state NOT IN ('Resolved', 'Closed')
GROUP BY previous_state
ORDER BY total_hours DESC;

SELECT COUNT(*) AS negative_gaps
FROM state_changes
WHERE sys_updated_at < previous_update_time;

SELECT
    number,
    sys_mod_count,
    incident_state,
    previous_state,
    sys_updated_at,
    previous_update_time
FROM state_changes
WHERE sys_updated_at < previous_update_time;

SELECT
    number,
    sys_mod_count,
    incident_state,
    previous_state,
    sys_updated_at,
    previous_update_time
FROM state_changes
WHERE previous_state = '-100'
   OR incident_state = '-100';

SELECT
    previous_state,
    COUNT(*) AS number_of_changes,
    ROUND(SUM(DATEDIFF(minute, previous_update_time, sys_updated_at)) / 60.0, 1) AS total_hours,
    ROUND(SUM(DATEDIFF(minute, previous_update_time, sys_updated_at)) / 60.0 / 24918.0, 1) AS hours_per_incident
FROM state_changes
WHERE previous_state IS NOT NULL
  AND previous_state NOT IN ('Resolved', 'Closed')
  AND sys_updated_at >= previous_update_time
GROUP BY previous_state
ORDER BY total_hours DESC;