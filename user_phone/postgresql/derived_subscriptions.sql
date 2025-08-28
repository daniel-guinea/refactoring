--DROP VIEW IF EXISTS dataset.derived_subscriptions;

CREATE VIEW dataset.derived_subscriptions AS
WITH
subscriptions_1 AS (
    SELECT 'persona' as tipo,
           id,
           TRIM(unnest(string_to_array("bundleIds", ','))) AS "bundleIds",
           amount,
           "isActive",
           "user",
           "userPhone",
           cast(NULL AS INTEGER) company,
           to_timestamp("createdAt"/1000) AT TIME ZONE 'PET' "createdAt",
           to_timestamp("updatedAt"/1000) AT TIME ZONE 'PET' "updatedAt",
           "dateActivated"
      FROM subscription
     WHERE "bundleIds" LIKE '%,%'

     UNION ALL

    SELECT 'persona' as tipo,
           id,
           TRIM("bundleIds") AS "bundleIds",
           amount,
           "isActive",
           "user",
           "userPhone",
           cast(NULL AS INTEGER) company,
           to_timestamp("createdAt"/1000) AT TIME ZONE 'PET' "createdAt",
           to_timestamp("updatedAt"/1000) AT TIME ZONE 'PET' "updatedAt",
           "dateActivated"
      FROM subscription
     WHERE "bundleIds" NOT LIKE '%,%'

     UNION ALL

    SELECT 'company' as tipo,
           id,
           "bundleIds",
           amount,
           "isActive",
           "user",
           "userPhone",
           company,
           to_timestamp("createdAt"/1000) AT TIME ZONE 'PET' "createdAt",
           to_timestamp("updatedAt"/1000) AT TIME ZONE 'PET' "updatedAt",
           "dateActivated"
      FROM company_subscription
),

subscriptions_2 AS (
    SELECT tipo,
           id,
           "bundleIds",
           amount,
           "isActive",
           "user",
           "userPhone",
           company,
           "createdAt",
           "updatedAt",
           ROW_NUMBER() OVER (PARTITION BY "userPhone", "bundleIds" ORDER BY "createdAt" DESC, "dateActivated" DESC) AS orden
      FROM subscriptions_1
)

SELECT tipo,
       id,
       "bundleIds",
       amount,
       "isActive",
       "user",
       "userPhone",
       company,
       "createdAt",
       "updatedAt"
  FROM subscriptions_2
 WHERE orden = 1
 ORDER BY tipo, "userPhone" ASC;

