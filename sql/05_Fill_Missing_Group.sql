SELECT TOP 5*
FROM incident_analysis

-- Run this file LAST. It replaces NULL groups after the analysis queries have used them.
UPDATE incident_analysis
SET assignment_group = 'No group assigned'
WHERE assignment_group IS NULL;
