-- DATA PREPARATION 2 - BUILD THE USER ANALYTICAL BASE
-- Purpose:
-- Create reliable user-, service- and campaign-level analytical summaries
-- that support the subsequent marketing analysis without double counting.
-- ============================================================================

CREATE OR REPLACE TABLE `YOUR_PROJECT.ASM3.user_service_summary` AS
WITH ordered AS (
  SELECT
    User_ID,
    Service_ID,
    SAFE_CAST(ServiceStartDate AS DATE) AS service_date,
    ServiceFee,
    ServiceType,
    AccessChannel
  FROM `YOUR_PROJECT.ASM3.Service_Records1`
)
SELECT
  User_ID,
  COUNT(*) AS service_count,
  MIN(service_date) AS first_service_date,
  MAX(service_date) AS last_service_date,
  ROUND(SUM(ServiceFee), 2) AS total_service_value,
  ROUND(AVG(ServiceFee), 2) AS avg_service_fee,
  ARRAY_AGG(ServiceType ORDER BY service_date, Service_ID LIMIT 1)[OFFSET(0)]
    AS first_service_type,
  ARRAY_AGG(AccessChannel ORDER BY service_date, Service_ID LIMIT 1)[OFFSET(0)]
    AS first_access_channel,
  ARRAY_AGG(ServiceType ORDER BY service_date DESC, Service_ID DESC LIMIT 1)[OFFSET(0)]
    AS latest_service_type,
  ARRAY_AGG(AccessChannel ORDER BY service_date DESC, Service_ID DESC LIMIT 1)[OFFSET(0)]
    AS latest_access_channel
FROM ordered
GROUP BY User_ID;

-- One row per User_ID x Campaign_ID. MAX(ResponseFlag) means the
-- user recorded at least one response to that campaign; CTR is averaged because
-- it is a rate, while engagement observations are summed.
CREATE OR REPLACE TABLE `YOUR_PROJECT.ASM3.campaign_user_summary` AS
SELECT
  User_ID,
  Campaign_ID,
  MAX(ResponseFlag) AS response_any,
  ROUND(AVG(CTR), 4) AS avg_ctr,
  SUM(EngagementCount) AS total_engagement,
  COUNT(*) AS source_observations
FROM `YOUR_PROJECT.ASM3.Campaign_respond`
GROUP BY User_ID, Campaign_ID;

-- One row per registered user. Service date provenance is retained
-- so absence from Service_Records1 is not automatically treated as no service.
CREATE OR REPLACE TABLE `YOUR_PROJECT.ASM3.user_analytics_base` AS
WITH campaign_by_user AS (
  SELECT
    User_ID,
    COUNT(*) AS campaign_contacts,
    SUM(response_any) AS campaign_responses,
    SAFE_DIVIDE(SUM(response_any), COUNT(*)) AS individual_response_rate,
    AVG(avg_ctr) AS avg_campaign_ctr,
    SUM(total_engagement) AS total_campaign_engagement
  FROM `YOUR_PROJECT.ASM3.campaign_user_summary`
  GROUP BY User_ID
),
joined AS (
  SELECT
    u.User_ID,
    u.Age,
    u.Gender,
    u.EmploymentStatus,
    u.IncomeBracket,
    u.Region,
    u.City,
    u.HouseholdSize,

    s.service_count,
    s.first_service_date,
    s.last_service_date AS service_record_last_date,
    s.total_service_value,
    s.avg_service_fee,
    s.first_service_type,
    s.first_access_channel,
    s.latest_service_type,
    s.latest_access_channel,

    a.AvgSessionMinutes,
    a.SpendingSegment,
    a.TelehealthSpend,
    a.FirstPurchaseDaysAfterInstall,
    a.PaymentMethod,
    SAFE_CAST(a.LastServiceDate AS DATE) AS app_last_service_date,

    COALESCE(c.campaign_contacts, 0) AS campaign_contacts,
    COALESCE(c.campaign_responses, 0) AS campaign_responses,
    c.individual_response_rate,
    c.avg_campaign_ctr,
    COALESCE(c.total_campaign_engagement, 0) AS total_campaign_engagement,

    CASE
      WHEN s.last_service_date IS NOT NULL AND a.LastServiceDate IS NOT NULL
        THEN GREATEST(s.last_service_date, SAFE_CAST(a.LastServiceDate AS DATE))
      WHEN s.last_service_date IS NOT NULL THEN s.last_service_date
      WHEN a.LastServiceDate IS NOT NULL THEN SAFE_CAST(a.LastServiceDate AS DATE)
      ELSE NULL
    END AS last_known_service_date,

    CASE
      WHEN s.User_ID IS NOT NULL AND a.LastServiceDate IS NOT NULL
        THEN 'Service record + App evidence'
      WHEN s.User_ID IS NOT NULL
        THEN 'Service record only'
      WHEN a.LastServiceDate IS NOT NULL
        THEN 'App-only service evidence'
      ELSE 'No known service evidence'
    END AS service_evidence_source,

    CASE
      WHEN s.User_ID IS NULL AND a.LastServiceDate IS NULL
        THEN 'No known service activity'
      WHEN s.User_ID IS NULL AND a.LastServiceDate IS NOT NULL
        THEN 'App-only service evidence'
      WHEN s.service_count = 1
        THEN 'One recorded service'
      WHEN s.service_count >= 2
        THEN 'Repeat service user'
      ELSE 'Unknown'
    END AS service_history_status

  FROM `YOUR_PROJECT.ASM3.User` u
  LEFT JOIN `YOUR_PROJECT.ASM3.user_service_summary` s USING (User_ID)
  LEFT JOIN `YOUR_PROJECT.ASM3.App_usage` a USING (User_ID)
  LEFT JOIN campaign_by_user c USING (User_ID)
)
SELECT
  *,
  DATE '2026-08-31' AS analytical_snapshot_date,
  CASE
    WHEN last_known_service_date IS NULL THEN NULL
    ELSE DATE_DIFF(DATE '2026-08-31', last_known_service_date, DAY)
  END AS service_recency_days
FROM joined;
SELECT
    COUNT(*) AS Total_Rows,
    COUNT(DISTINCT User_ID) AS Distinct_Users,
    COUNT(*) - COUNT(DISTINCT User_ID) AS Duplicate_User_Rows
FROM `YOUR_PROJECT.ASM3.user_analytics_base`;

-- ============================================================================
