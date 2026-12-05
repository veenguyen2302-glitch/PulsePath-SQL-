-- BUSINESS QUESTION 2 - SERVICE JOURNEY
-- HOW DO USERS PARTICIPATE ACROSS THE PULSEPATH SERVICE ECOSYSTEM?
-- ============================================================================

-- One tidy service/access-channel mix table. Recorded ServiceFee is
-- described as recorded service value, not total organisational revenue.
WITH service_type AS (
  SELECT
    'ServiceType' AS dimension,
    ServiceType AS category,
    COUNT(*) AS service_events,
    COUNT(DISTINCT User_ID) AS distinct_users,
    ROUND(AVG(ServiceFee), 2) AS avg_service_fee,
    ROUND(SUM(ServiceFee), 2) AS recorded_service_value
  FROM `YOUR_PROJECT.ASM3.Service_Records1`
  GROUP BY ServiceType
),
access_channel AS (
  SELECT
    'AccessChannel' AS dimension,
    AccessChannel AS category,
    COUNT(*) AS service_events,
    COUNT(DISTINCT User_ID) AS distinct_users,
    ROUND(AVG(ServiceFee), 2) AS avg_service_fee,
    ROUND(SUM(ServiceFee), 2) AS recorded_service_value
  FROM `YOUR_PROJECT.ASM3.Service_Records1`
  GROUP BY AccessChannel
),
combined AS (
  SELECT * FROM service_type
  UNION ALL
  SELECT * FROM access_channel
)
SELECT
  *,
  ROUND(
    100 * SAFE_DIVIDE(
      service_events,
      SUM(service_events) OVER (PARTITION BY dimension)
    ),
    2
  ) AS activity_share_pct,
  ROUND(
    100 * SAFE_DIVIDE(
      recorded_service_value,
      SUM(recorded_service_value) OVER (PARTITION BY dimension)
    ),
    2
  ) AS value_share_pct
FROM combined
ORDER BY dimension, service_events DESC;

-- First-to-second ServiceType transitions among repeat users. Keep
-- only the pathway that directly adds business insight; additional channel-pathway
-- variants are supporting exploration rather than core analysis.
WITH ordered AS (
  SELECT
    User_ID,
    Service_ID,
    ServiceType,
    ROW_NUMBER() OVER (
      PARTITION BY User_ID
      ORDER BY SAFE_CAST(ServiceStartDate AS DATE), Service_ID
    ) AS service_sequence
  FROM `YOUR_PROJECT.ASM3.Service_Records1`
),
pathway AS (
  SELECT
    User_ID,
    MAX(IF(service_sequence = 1, ServiceType, NULL)) AS first_service_type,
    MAX(IF(service_sequence = 2, ServiceType, NULL)) AS second_service_type
  FROM ordered
  WHERE service_sequence <= 2
  GROUP BY User_ID
  HAVING second_service_type IS NOT NULL
)
SELECT
  first_service_type,
  second_service_type,
  COUNT(*) AS users,
  ROUND(
    100 * SAFE_DIVIDE(
      COUNT(*),
      SUM(COUNT(*)) OVER (PARTITION BY first_service_type)
    ),
    2
  ) AS transition_pct
FROM pathway
GROUP BY first_service_type, second_service_type
ORDER BY first_service_type, users DESC;

-- ============================================================================
