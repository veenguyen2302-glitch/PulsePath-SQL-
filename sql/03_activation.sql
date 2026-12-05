-- BUSINESS QUESTION 1 - ACTIVATION
-- HOW QUICKLY DOES INITIAL INTEREST BECOME PARTICIPATION?
-- ============================================================================
-- Q1A - ACTIVATION TIMING
-- Purpose:
-- Understand how long recorded app purchasers take to make their first
-- purchase and identify whether a meaningful activation-delay tail exists.

WITH eligible AS (
  SELECT FirstPurchaseDaysAfterInstall AS activation_days
  FROM `YOUR_PROJECT.ASM3.App_usage`
  WHERE FirstPurchaseDaysAfterInstall IS NOT NULL
)
SELECT
  COUNT(*) AS users,
  ROUND(AVG(activation_days), 2) AS mean_days,
  APPROX_QUANTILES(activation_days, 100)[OFFSET(50)] AS median_days,
  APPROX_QUANTILES(activation_days, 100)[OFFSET(75)] AS p75_days,
  APPROX_QUANTILES(activation_days, 100)[OFFSET(90)] AS p90_days,
  MIN(activation_days) AS min_days,
  MAX(activation_days) AS max_days
FROM eligible;

--Interpretable activation bands for the report visual.
SELECT
  CASE
    WHEN FirstPurchaseDaysAfterInstall <= 7  THEN '01. 1-7 days'
    WHEN FirstPurchaseDaysAfterInstall <= 14 THEN '02. 8-14 days'
    WHEN FirstPurchaseDaysAfterInstall <= 30 THEN '03. 15-30 days'
    WHEN FirstPurchaseDaysAfterInstall <= 60 THEN '04. 31-60 days'
    WHEN FirstPurchaseDaysAfterInstall <= 90 THEN '05. 61-90 days'
    ELSE '06. 91+ days'
  END AS activation_band,
  COUNT(*) AS users,
  ROUND(100 * SAFE_DIVIDE(COUNT(*), SUM(COUNT(*)) OVER()), 2) AS pct_users
FROM `YOUR_PROJECT.ASM3.App_usage`
WHERE FirstPurchaseDaysAfterInstall IS NOT NULL
GROUP BY activation_band
ORDER BY activation_band;

-- --------------------------------------------------------------------------
-- Q1B - ACTIVATION SPEED AND SUBSEQUENT ENGAGEMENT
-- Purpose:
-- Examine whether slower activation is associated with weaker subsequent
-- app engagement, repeat service use or recorded service value.
-- --------------------------------------------------------------------------
WITH activation_groups AS (
  SELECT
    *,
    CASE
      WHEN FirstPurchaseDaysAfterInstall <= 30 THEN '01. <=30 days'
      WHEN FirstPurchaseDaysAfterInstall <= 60 THEN '02. 31-60 days'
      ELSE '03. >60 days'
    END AS activation_group
  FROM `YOUR_PROJECT.ASM3.user_analytics_base`
  WHERE FirstPurchaseDaysAfterInstall IS NOT NULL
)
SELECT
  activation_group,
  COUNT(*) AS users,
  ROUND(AVG(FirstPurchaseDaysAfterInstall), 2) AS avg_activation_days,
  ROUND(AVG(AvgSessionMinutes), 2) AS avg_session_minutes,
  ROUND(AVG(TelehealthSpend), 2) AS avg_telehealth_spend,
  COUNTIF(service_count IS NOT NULL) AS users_with_service_records,
  ROUND(
    100 * SAFE_DIVIDE(COUNTIF(service_count IS NOT NULL), COUNT(*)),
    2
  ) AS service_record_participation_pct,
  ROUND(
    100 * SAFE_DIVIDE(
      COUNTIF(service_count >= 2),
      COUNTIF(service_count IS NOT NULL)
    ),
    2
  ) AS repeat_rate_among_service_users_pct,
  ROUND(AVG(IF(service_count IS NOT NULL, service_count, NULL)), 2)
    AS avg_service_frequency,
  ROUND(AVG(total_service_value), 2) AS avg_recorded_service_value
FROM activation_groups
GROUP BY activation_group
ORDER BY activation_group;

-- ============================================================================
