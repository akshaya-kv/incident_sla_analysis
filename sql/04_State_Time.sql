SELECT
    number,
    previous_state AS state,
    DATEDIFF(minute, previous_update_time, sys_updated_at) / 60.0 AS hours_in_state
INTO state_time
FROM state_changes
WHERE previous_state IS NOT NULL
  AND previous_state NOT IN ('Resolved', 'Closed', '-100')
  AND sys_updated_at >= previous_update_time;

SELECT
    state,
    COUNT(*) AS number_of_changes,
    ROUND(SUM(hours_in_state), 1) AS total_hours
FROM state_time
GROUP BY state
ORDER BY total_hours DESC;

SELECT COUNT(*) AS total_rows
FROM state_time;