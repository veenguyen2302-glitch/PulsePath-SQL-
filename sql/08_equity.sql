-- BUSINESS QUESTION 6 - RESPONSIBLE GROWTH
-- ARE PARTICIPATION AND ENGAGEMENT OPPORTUNITIES EQUITABLE?
-- ============================================================================

-- #Description:
-- Compare participation, retention, activation, campaign engagement and
-- downstream service uptake across the major demographic and geographic
-- dimensions identified in the case: Region, City, IncomeBracket,
-- EmploymentStatus, HouseholdSize and AgeGroup.
--
-- These comparisons are descriptive. Sample sizes and eligible denominators
-- are retained to support cautious interpretation and responsible
-- personalisation.

CREATE OR REPLACE TABLE `YOUR_PROJECT.ASM3.equity_summary` AS

WITH segments AS (

  SELECT
    User_ID,
    'Region' AS dimension,
    CAST(Region AS STRING) AS segment
  FROM `YOUR_PROJECT.ASM3.user_analytics_base`

  UNION ALL

  SELECT
    User_ID,
    'City',
    CAST(City AS STRING)
  FROM `YOUR_PROJECT.ASM3.user_analytics_base`

  UNION ALL

  SELECT
    User_ID,
    'IncomeBracket',
    CAST(IncomeBracket AS STRING)
  FROM `YOUR_PROJECT.ASM3.user_analytics_base`

  UNION ALL

  SELECT
    User_ID,
    'EmploymentStatus',
    CAST(EmploymentStatus AS STRING)
  FROM `YOUR_PROJECT.ASM3.user_analytics_base`

  UNION ALL

  SELECT
    User_ID,
    'HouseholdSize',
    CAST(HouseholdSize AS STRING)
  FROM `YOUR_PROJECT.ASM3.user_analytics_base`

  UNION ALL

  SELECT
    User_ID,
    'AgeGroup',
    CASE
      WHEN Age BETWEEN 18 AND 24 THEN '18-24'
      WHEN Age BETWEEN 25 AND 34 THEN '25-34'
      WHEN Age BETWEEN 35 AND 44 THEN '35-44'
      WHEN Age BETWEEN 45 AND 54 THEN '45-54'
      WHEN Age BETWEEN 55 AND 64 THEN '55-64'
      ELSE '65+'
    END
  FROM `YOUR_PROJECT.ASM3.user_analytics_base`
),

user_metrics AS (

  SELECT
    s.dimension,
    s.segment,

    COUNT(*) AS users,

    ROUND(
      100 * SAFE_DIVIDE(
        COUNTIF(b.last_known_service_date IS NOT NULL),
        COUNT(*)
      ),
      2
    ) AS known_service_participation_pct,

    ROUND(
      100 * SAFE_DIVIDE(
        COUNTIF(b.service_count >= 2),
        COUNTIF(b.service_count IS NOT NULL)
      ),
      2
    ) AS repeat_rate_among_service_users_pct,

    -- Show the denominator used for activation analysis
    COUNTIF(b.FirstPurchaseDaysAfterInstall IS NOT NULL)
      AS activation_users,

    APPROX_QUANTILES(
      b.FirstPurchaseDaysAfterInstall,
      100
    )[OFFSET(50)] AS median_activation_days,

    ROUND(
      100 * SAFE_DIVIDE(
        COUNTIF(b.campaign_contacts > 0),
        COUNT(*)
      ),
      2
    ) AS campaign_exposed_users_pct,

    ROUND(
      100 * SAFE_DIVIDE(
        SUM(b.campaign_responses),
        SUM(b.campaign_contacts)
      ),
      2
    ) AS campaign_response_rate_pct

  FROM segments s
  JOIN `YOUR_PROJECT.ASM3.user_analytics_base` b
    USING (User_ID)

  GROUP BY
    s.dimension,
    s.segment
),

uptake_metrics AS (

  SELECT
    s.dimension,
    s.segment,

    -- Exposure-level denominator
    COUNT(*) AS eligible_60d_exposures,

    -- User-level denominator helps interpretation when users have
    -- multiple campaign exposures
    COUNT(DISTINCT p.User_ID) AS eligible_60d_users,

    SUM(p.uptake_60d) AS observed_uptake_exposures,

    ROUND(
      100 * SAFE_DIVIDE(
        SUM(p.uptake_60d),
        COUNT(*)
      ),
      2
    ) AS uptake_60d_pct

  FROM `YOUR_PROJECT.ASM3.post_campaign_uptake_60d` p
  JOIN segments s
    USING (User_ID)

  GROUP BY
    s.dimension,
    s.segment
)

SELECT
  u.dimension,
  u.segment,
  u.users,
  u.known_service_participation_pct,
  u.repeat_rate_among_service_users_pct,
  u.activation_users,
  u.median_activation_days,
  u.campaign_exposed_users_pct,
  u.campaign_response_rate_pct,

  p.eligible_60d_exposures,
  p.eligible_60d_users,
  p.observed_uptake_exposures,
  p.uptake_60d_pct

FROM user_metrics u

LEFT JOIN uptake_metrics p
  USING (dimension, segment)

ORDER BY
  dimension,
  segment;

-- Review complete equity output
SELECT *
FROM `YOUR_PROJECT.ASM3.equity_summary`
ORDER BY dimension, segment;



-- ============================================================================
-- END OF STREAMLINED MIS784 ANALYSIS
-- ============================================================================


