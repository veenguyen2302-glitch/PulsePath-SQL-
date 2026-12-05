-- BUSINESS QUESTION 4 - REACTIVATION
-- WHICH USERS REPRESENT THE MOST ACTIONABLE RE-ENGAGEMENT OPPORTUNITIES?
-- ============================================================================

-- Q4 - REACTIVATION OPPORTUNITY SEGMENTATION
-- Purpose:
-- Prioritise practical re-engagement opportunities among one-time,
-- historically higher-value and previously engaged inactive users.
CREATE OR REPLACE TABLE `YOUR_PROJECT.ASM3.reactivation_priority` AS
WITH benchmarks AS (
  SELECT
    APPROX_QUANTILES(total_service_value, 100)[OFFSET(50)] AS median_service_value,
    (
      SELECT APPROX_QUANTILES(AvgSessionMinutes, 100)[OFFSET(50)]
      FROM `YOUR_PROJECT.ASM3.user_analytics_base`
      WHERE AvgSessionMinutes IS NOT NULL
    ) AS median_session_minutes
  FROM `YOUR_PROJECT.ASM3.user_analytics_base`
  WHERE total_service_value IS NOT NULL
)
SELECT
  l.*,
  CASE
    WHEN l.service_count = 1
         AND l.lifecycle_segment IN ('02. At-risk', '03. Inactive')
      THEN '1. One-time users becoming inactive'

    WHEN l.lifecycle_segment IN ('03. Inactive', '04. Long inactive')
         AND l.total_service_value >= b.median_service_value
      THEN '2. Historically higher-value inactive users'

    WHEN l.lifecycle_segment IN ('03. Inactive', '04. Long inactive')
         AND (
           l.campaign_responses >= 1
           OR l.AvgSessionMinutes >= b.median_session_minutes
         )
      THEN '3. Previously responsive / digitally engaged inactive users'

    ELSE 'Other / monitor'
  END AS reactivation_group
FROM `YOUR_PROJECT.ASM3.user_lifecycle` l
CROSS JOIN benchmarks b;

-- Size and characteristics of the three practical priority groups.
SELECT
  reactivation_group,
  COUNT(*) AS users,
  ROUND(AVG(service_recency_days), 1) AS avg_recency_days,
  ROUND(AVG(service_count), 2) AS avg_recorded_services,
  ROUND(AVG(total_service_value), 2) AS avg_recorded_service_value,
  ROUND(AVG(AvgSessionMinutes), 2) AS avg_session_minutes,
  ROUND(AVG(individual_response_rate) * 100, 2) AS avg_individual_response_rate_pct
FROM `YOUR_PROJECT.ASM3.reactivation_priority`
GROUP BY reactivation_group
ORDER BY reactivation_group;

-- ============================================================================
