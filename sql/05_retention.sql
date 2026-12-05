-- BUSINESS QUESTION 3 - RETENTION
-- WHERE DOES PARTICIPATION BEGIN TO BREAK DOWN?
-- ============================================================================

-- Q3A - EVIDENCE-BASED INACTIVITY BENCHMARK
-- Purpose:
-- Determine typical time gaps between consecutive services and establish
-- defensible inactivity thresholds from observed behaviour.
CREATE OR REPLACE TABLE `YOUR_PROJECT.ASM3.service_gap_thresholds` AS
WITH ordered AS (
  SELECT
    User_ID,
    Service_ID,
    SAFE_CAST(ServiceStartDate AS DATE) AS service_date,
    LAG(SAFE_CAST(ServiceStartDate AS DATE)) OVER (
      PARTITION BY User_ID
      ORDER BY SAFE_CAST(ServiceStartDate AS DATE), Service_ID
    ) AS previous_service_date
  FROM `YOUR_PROJECT.ASM3.Service_Records1`
),
gaps AS (
  SELECT DATE_DIFF(service_date, previous_service_date, DAY) AS gap_days
  FROM ordered
  WHERE previous_service_date IS NOT NULL
),
percentiles AS (
  SELECT
    PERCENTILE_CONT(gap_days, 0.50) OVER() AS median_gap_days,
    PERCENTILE_CONT(gap_days, 0.75) OVER() AS p75_gap_days,
    PERCENTILE_CONT(gap_days, 0.90) OVER() AS p90_gap_days
  FROM gaps
  QUALIFY ROW_NUMBER() OVER() = 1
)
SELECT
  (SELECT COUNT(*) FROM gaps) AS observed_interservice_gaps,
  ROUND(median_gap_days, 1) AS median_gap_days,
  ROUND(p75_gap_days, 1) AS p75_gap_days,
  ROUND(p90_gap_days, 1) AS p90_gap_days
FROM percentiles;

SELECT *
FROM `YOUR_PROJECT.ASM3.service_gap_thresholds`;

-- ============================================================================
-- Q3B - USER LIFECYCLE AND RETENTION SEGMENTATION
-- Purpose:
-- Identify active, at-risk, inactive and long-inactive users while
-- preserving users with incomplete or app-only service evidence
-- ============================================================================

CREATE OR REPLACE TABLE `YOUR_PROJECT.ASM3.user_lifecycle` AS
SELECT
  b.*,
  CASE
    WHEN b.last_known_service_date IS NULL THEN '05. Unknown / insufficient history'
    WHEN b.service_recency_days <= t.median_gap_days THEN '01. Active / Recent'
    WHEN b.service_recency_days <= t.p75_gap_days THEN '02. At-risk'
    WHEN b.service_recency_days <= t.p90_gap_days THEN '03. Inactive'
    ELSE '04. Long inactive'
  END AS lifecycle_segment
FROM `YOUR_PROJECT.ASM3.user_analytics_base` b
CROSS JOIN `YOUR_PROJECT.ASM3.service_gap_thresholds` t;

SELECT
  lifecycle_segment,
  service_history_status,
  COUNT(*) AS users,
  ROUND(100 * SAFE_DIVIDE(COUNT(*), SUM(COUNT(*)) OVER()), 2) AS pct_all_users
FROM `YOUR_PROJECT.ASM3.user_lifecycle`
GROUP BY lifecycle_segment, service_history_status
ORDER BY lifecycle_segment, users DESC;

-- ============================================================================
