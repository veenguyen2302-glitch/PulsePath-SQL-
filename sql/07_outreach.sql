-- BUSINESS QUESTION 5 - OUTREACH PERFORMANCE
-- WHICH CHANNELS DELIVER THE RIGHT MARKETING OUTCOMES?
-- ============================================================================

-- Q5A - CAMPAIGN RESPONSE AND COST EFFICIENCY
-- Purpose:
-- Compare outreach channels on response, CTR, engagement and cost efficiency
-- to support future campaign resource allocation.
CREATE OR REPLACE TABLE `YOUR_PROJECT.ASM3.outreach_response_efficiency` AS
WITH exposure_metrics AS (
  SELECT
    c.OutreachType,
    COUNT(DISTINCT r.Campaign_ID) AS campaigns,
    COUNT(*) AS exposure_records,
    COUNT(DISTINCT r.User_ID) AS unique_exposed_users,
    SUM(r.response_any) AS responding_exposures,
    COUNT(DISTINCT IF(r.response_any = 1, r.User_ID, NULL)) AS unique_responding_users,
    AVG(r.avg_ctr) AS avg_ctr,
    SUM(r.total_engagement) AS total_engagement
  FROM `YOUR_PROJECT.ASM3.campaign_user_summary` r
  JOIN `YOUR_PROJECT.ASM3.Outreach_campaigns` c USING (Campaign_ID)
  GROUP BY c.OutreachType
),
budget AS (
  SELECT
    OutreachType,
    SUM(OutreachBudget) AS total_budget
  FROM `YOUR_PROJECT.ASM3.Outreach_campaigns`
  GROUP BY OutreachType
)
SELECT
  e.OutreachType,
  e.campaigns,
  e.exposure_records,
  e.unique_exposed_users,
  e.responding_exposures,
  e.unique_responding_users,
  ROUND(100 * SAFE_DIVIDE(e.responding_exposures, e.exposure_records), 2)
    AS response_rate_pct,
  ROUND(e.avg_ctr * 100, 2) AS avg_ctr_pct,
  e.total_engagement,
  ROUND(b.total_budget, 2) AS total_budget,
  ROUND(SAFE_DIVIDE(b.total_budget, e.unique_responding_users), 2)
    AS cost_per_unique_responding_user,
  ROUND(SAFE_DIVIDE(e.total_engagement * 1000, b.total_budget), 2)
    AS engagement_per_1000
FROM exposure_metrics e
JOIN budget b USING (OutreachType)
ORDER BY response_rate_pct DESC;

SELECT *
FROM `YOUR_PROJECT.ASM3.outreach_response_efficiency`
ORDER BY response_rate_pct DESC;

-- Q5B - POST-CAMPAIGN SERVICE UPTAKE
-- Purpose:
-- Examine whether campaign exposure is descriptively associated with
-- subsequent service participation within a complete follow-up window.
WITH windows AS (
  SELECT 30 AS followup_days
  UNION ALL
  SELECT 60
),
eligible AS (
  SELECT
    w.followup_days,
    r.User_ID,
    r.Campaign_ID,
    SAFE_CAST(c.OutreachDate AS DATE) AS outreach_date
  FROM windows w
  CROSS JOIN `YOUR_PROJECT.ASM3.campaign_user_summary` r
  JOIN `YOUR_PROJECT.ASM3.Outreach_campaigns` c USING (Campaign_ID)
  WHERE DATE_DIFF(
    DATE '2026-08-31',
    SAFE_CAST(c.OutreachDate AS DATE),
    DAY
  ) >= w.followup_days
),
outcomes AS (
  SELECT
    e.followup_days,
    e.User_ID,
    e.Campaign_ID,
    e.outreach_date,
    COUNT(s.Service_ID) AS services_in_window
  FROM eligible e
  LEFT JOIN `YOUR_PROJECT.ASM3.Service_Records1` s
    ON e.User_ID = s.User_ID
   AND SAFE_CAST(s.ServiceStartDate AS DATE) > e.outreach_date
   AND SAFE_CAST(s.ServiceStartDate AS DATE)
       <= DATE_ADD(e.outreach_date, INTERVAL e.followup_days DAY)
  GROUP BY e.followup_days, e.User_ID, e.Campaign_ID, e.outreach_date
)
SELECT
  followup_days,
  COUNT(DISTINCT Campaign_ID) AS eligible_campaigns,
  COUNT(*) AS eligible_exposures,
  COUNTIF(services_in_window > 0) AS exposures_with_service,
  ROUND(
    100 * SAFE_DIVIDE(COUNTIF(services_in_window > 0), COUNT(*)),
    2
  ) AS observed_uptake_pct
FROM outcomes
GROUP BY followup_days
ORDER BY followup_days;

-- #Description: Primary 60-day exposure-level table. Campaigns without a complete
-- 60-day window are excluded. A service can be associated with more than one prior
-- exposure, so this is not incremental conversion attribution.
CREATE OR REPLACE TABLE `YOUR_PROJECT.ASM3.post_campaign_uptake_60d` AS
WITH eligible AS (
  SELECT
    r.User_ID,
    r.Campaign_ID,
    r.response_any,
    r.avg_ctr,
    r.total_engagement,
    c.OutreachType,
    c.TargetSegment,
    SAFE_CAST(c.OutreachDate AS DATE) AS outreach_date
  FROM `YOUR_PROJECT.ASM3.campaign_user_summary` r
  JOIN `YOUR_PROJECT.ASM3.Outreach_campaigns` c USING (Campaign_ID)
  WHERE DATE_DIFF(
    DATE '2026-08-31',
    SAFE_CAST(c.OutreachDate AS DATE),
    DAY
  ) >= 60
),
outcomes AS (
  SELECT
    e.*,
    COUNT(s.Service_ID) AS services_within_60d,
    MIN(SAFE_CAST(s.ServiceStartDate AS DATE)) AS first_service_within_60d
  FROM eligible e
  LEFT JOIN `YOUR_PROJECT.ASM3.Service_Records1` s
    ON e.User_ID = s.User_ID
   AND SAFE_CAST(s.ServiceStartDate AS DATE) > e.outreach_date
   AND SAFE_CAST(s.ServiceStartDate AS DATE)
       <= DATE_ADD(e.outreach_date, INTERVAL 60 DAY)
  GROUP BY
    e.User_ID,
    e.Campaign_ID,
    e.response_any,
    e.avg_ctr,
    e.total_engagement,
    e.OutreachType,
    e.TargetSegment,
    e.outreach_date
)
SELECT
  *,
  CAST(services_within_60d > 0 AS INT64) AS uptake_60d,
  CASE
    WHEN first_service_within_60d IS NULL THEN NULL
    ELSE DATE_DIFF(first_service_within_60d, outreach_date, DAY)
  END AS days_to_service
FROM outcomes;

-- #Description: Responder vs non-responder downstream service association.
SELECT
  CASE WHEN response_any = 1 THEN 'Responder' ELSE 'Non-responder' END AS response_group,
  COUNT(*) AS eligible_exposures,
  SUM(uptake_60d) AS exposures_with_service,
  ROUND(100 * SAFE_DIVIDE(SUM(uptake_60d), COUNT(*)), 2) AS uptake_60d_pct,
  APPROX_QUANTILES(days_to_service, 100)[OFFSET(50)] AS median_days_to_service
FROM `YOUR_PROJECT.ASM3.post_campaign_uptake_60d`
GROUP BY response_group
ORDER BY response_group;

-- Q5C - INTEGRATED CHANNEL PERFORMANCE
-- Purpose:
-- Compare response, downstream service uptake and campaign cost together,
-- recognising that the strongest channel may differ by marketing objective.
CREATE OR REPLACE TABLE `YOUR_PROJECT.ASM3.outreach_response_uptake_summary` AS
WITH channel_outcomes AS (
  SELECT
    OutreachType,
    COUNT(DISTINCT Campaign_ID) AS eligible_campaigns,
    COUNT(*) AS eligible_exposures,
    COUNT(DISTINCT User_ID) AS unique_exposed_users,
    SUM(response_any) AS responding_exposures,
    COUNT(DISTINCT IF(response_any = 1, User_ID, NULL)) AS unique_responding_users,
    SUM(uptake_60d) AS observed_uptake_exposures,
    AVG(avg_ctr) AS avg_ctr,
    SUM(total_engagement) AS total_engagement
  FROM `YOUR_PROJECT.ASM3.post_campaign_uptake_60d`
  GROUP BY OutreachType
),
eligible_budget AS (
  SELECT
    OutreachType,
    SUM(OutreachBudget) AS total_budget
  FROM `YOUR_PROJECT.ASM3.Outreach_campaigns`
  WHERE DATE_DIFF(
    DATE '2026-08-31',
    SAFE_CAST(OutreachDate AS DATE),
    DAY
  ) >= 60
  GROUP BY OutreachType
)
SELECT
  o.OutreachType,
  o.eligible_campaigns,
  o.eligible_exposures,
  o.unique_exposed_users,
  o.responding_exposures,
  o.unique_responding_users,
  ROUND(100 * SAFE_DIVIDE(o.responding_exposures, o.eligible_exposures), 2)
    AS response_rate_pct,
  ROUND(o.avg_ctr * 100, 2) AS avg_ctr_pct,
  o.total_engagement,
  o.observed_uptake_exposures,
  ROUND(100 * SAFE_DIVIDE(o.observed_uptake_exposures, o.eligible_exposures), 2)
    AS uptake_60d_pct,
  ROUND(b.total_budget, 2) AS total_budget,
  ROUND(SAFE_DIVIDE(b.total_budget, o.responding_exposures), 2)
    AS cost_per_responding_exposure,
  ROUND(SAFE_DIVIDE(b.total_budget, o.unique_responding_users), 2)
    AS cost_per_unique_responding_user,
  ROUND(SAFE_DIVIDE(b.total_budget, o.observed_uptake_exposures), 2)
    AS cost_per_observed_uptake_exposure
FROM channel_outcomes o
JOIN eligible_budget b USING (OutreachType)
ORDER BY uptake_60d_pct DESC;

SELECT *
FROM `YOUR_PROJECT.ASM3.outreach_response_uptake_summary`
ORDER BY uptake_60d_pct DESC;

-- ============================================================================
