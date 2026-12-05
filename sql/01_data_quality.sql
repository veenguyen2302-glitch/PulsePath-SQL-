-- DATA PREPARATION 1 - DATA QUALITY AND ANALYTICAL GRAIN
-- Purpose:
-- Confirm the structure, quality and analytical grain of the five datasets
-- before joining them, preventing duplicated users, service values or
-- campaign expenditure.
WITH response_pairs AS (
  SELECT COUNT(*) AS unique_user_campaign_pairs
  FROM (
    SELECT DISTINCT User_ID, Campaign_ID
    FROM `YOUR_PROJECT.ASM3.Campaign_respond`
  )
)
SELECT
  'User' AS source_table,
  COUNT(*) AS `rows`,
  COUNT(DISTINCT User_ID) AS distinct_users,
  CAST(NULL AS INT64) AS distinct_services,
  CAST(NULL AS INT64) AS distinct_campaigns,
  CAST(NULL AS INT64) AS unique_user_campaign_pairs,
  CAST(NULL AS DATE) AS min_date,
  CAST(NULL AS DATE) AS max_date,
  '1 row per User_ID' AS analytical_grain
FROM `YOUR_PROJECT.ASM3.User`

UNION ALL

SELECT
  'Service_Records1',
  COUNT(*),
  COUNT(DISTINCT User_ID),
  COUNT(DISTINCT Service_ID),
  NULL,
  NULL,
  MIN(SAFE_CAST(ServiceStartDate AS DATE)),
  MAX(SAFE_CAST(ServiceStartDate AS DATE)),
  '1 row per Service_ID'
FROM `YOUR_PROJECT.ASM3.Service_Records1`

UNION ALL

SELECT
  'App_usage',
  COUNT(*),
  COUNT(DISTINCT User_ID),
  NULL,
  NULL,
  NULL,
  MIN(SAFE_CAST(LastServiceDate AS DATE)),
  MAX(SAFE_CAST(LastServiceDate AS DATE)),
  '1 row per app User_ID'
FROM `YOUR_PROJECT.ASM3.App_usage`

UNION ALL

SELECT
  'Outreach_campaigns',
  COUNT(*),
  NULL,
  NULL,
  COUNT(DISTINCT Campaign_ID),
  NULL,
  MIN(SAFE_CAST(OutreachDate AS DATE)),
  MAX(SAFE_CAST(OutreachDate AS DATE)),
  '1 row per Campaign_ID'
FROM `YOUR_PROJECT.ASM3.Outreach_campaigns`

UNION ALL

SELECT
  'Campaign_respond',
  COUNT(*),
  COUNT(DISTINCT User_ID),
  NULL,
  COUNT(DISTINCT Campaign_ID),
  (SELECT unique_user_campaign_pairs FROM response_pairs),
  NULL,
  NULL,
  '1 response observation; User_ID x Campaign_ID may repeat'
FROM `YOUR_PROJECT.ASM3.Campaign_respond`;

-- Compact key, validity and missingness audit. Only checks that can
-- materially affect later marketing analysis are retained.
SELECT 'Duplicate User_ID in User' AS check_name,
       COUNT(*) - COUNT(DISTINCT User_ID) AS issue_count
FROM `YOUR_PROJECT.ASM3.User`

UNION ALL
SELECT 'Duplicate Service_ID',
       COUNT(*) - COUNT(DISTINCT Service_ID)
FROM `YOUR_PROJECT.ASM3.Service_Records1`

UNION ALL
SELECT 'Duplicate Campaign_ID',
       COUNT(*) - COUNT(DISTINCT Campaign_ID)
FROM `YOUR_PROJECT.ASM3.Outreach_campaigns`

UNION ALL
SELECT 'Repeated User_ID x Campaign_ID pairs',
       COUNT(*)
FROM (
  SELECT User_ID, Campaign_ID
  FROM `YOUR_PROJECT.ASM3.Campaign_respond`
  GROUP BY User_ID, Campaign_ID
  HAVING COUNT(*) > 1
)

UNION ALL
SELECT 'Missing ServiceEndDate',
       COUNTIF(ServiceEndDate IS NULL)
FROM `YOUR_PROJECT.ASM3.Service_Records1`

UNION ALL
SELECT 'Missing SpendingSegment',
       COUNTIF(SpendingSegment IS NULL)
FROM `YOUR_PROJECT.ASM3.App_usage`

UNION ALL
SELECT 'Invalid/negative ServiceFee',
       COUNTIF(ServiceFee < 0)
FROM `YOUR_PROJECT.ASM3.Service_Records1`

UNION ALL
SELECT 'Invalid FirstPurchaseDaysAfterInstall',
       COUNTIF(FirstPurchaseDaysAfterInstall < 0)
FROM `YOUR_PROJECT.ASM3.App_usage`

UNION ALL
SELECT 'Invalid ResponseFlag',
       COUNTIF(ResponseFlag NOT IN (0, 1))
FROM `YOUR_PROJECT.ASM3.Campaign_respond`

UNION ALL
SELECT 'Invalid CTR',
       COUNTIF(CTR < 0 OR CTR > 1)
FROM `YOUR_PROJECT.ASM3.Campaign_respond`

UNION ALL
SELECT 'Negative EngagementCount',
       COUNTIF(EngagementCount < 0)
FROM `YOUR_PROJECT.ASM3.Campaign_respond`;

-- One concise cardinality check. It demonstrates why raw Service
-- Records and raw Campaign responses must not be joined directly and why budget
-- must remain at Campaign_ID grain.
WITH common_users AS (
  SELECT DISTINCT User_ID
  FROM `YOUR_PROJECT.ASM3.Service_Records1`
  INTERSECT DISTINCT
  SELECT DISTINCT User_ID
  FROM `YOUR_PROJECT.ASM3.Campaign_respond`
),
service_baseline AS (
  SELECT SUM(ServiceFee) AS service_value
  FROM `YOUR_PROJECT.ASM3.Service_Records1`
  WHERE User_ID IN (SELECT User_ID FROM common_users)
),
naive_service_response AS (
  SELECT SUM(s.ServiceFee) AS joined_service_value
  FROM `YOUR_PROJECT.ASM3.Service_Records1` s
  JOIN `YOUR_PROJECT.ASM3.Campaign_respond` r USING (User_ID)
),
budget_baseline AS (
  SELECT SUM(OutreachBudget) AS campaign_budget
  FROM `YOUR_PROJECT.ASM3.Outreach_campaigns`
),
naive_budget_join AS (
  SELECT SUM(c.OutreachBudget) AS joined_budget
  FROM `YOUR_PROJECT.ASM3.Outreach_campaigns` c
  JOIN `YOUR_PROJECT.ASM3.Campaign_respond` r USING (Campaign_ID)
),
response_grain AS (
  SELECT
    COUNT(*) AS raw_response_rows,
    COUNT(DISTINCT CONCAT(CAST(User_ID AS STRING), '|', CAST(Campaign_ID AS STRING)))
      AS user_campaign_pairs
  FROM `YOUR_PROJECT.ASM3.Campaign_respond`
)
SELECT
  ROUND(sb.service_value, 2) AS correct_service_value_common_users,
  ROUND(nsr.joined_service_value, 2) AS naive_join_service_value,
  ROUND(SAFE_DIVIDE(nsr.joined_service_value, sb.service_value), 2)
    AS service_value_inflation_factor,
  ROUND(bb.campaign_budget, 2) AS correct_campaign_budget,
  ROUND(nbj.joined_budget, 2) AS naive_join_budget,
  ROUND(SAFE_DIVIDE(nbj.joined_budget, bb.campaign_budget), 2)
    AS budget_inflation_factor,
  rg.raw_response_rows,
  rg.user_campaign_pairs
FROM service_baseline sb
CROSS JOIN naive_service_response nsr
CROSS JOIN budget_baseline bb
CROSS JOIN naive_budget_join nbj
CROSS JOIN response_grain rg;

-- ============================================================================
