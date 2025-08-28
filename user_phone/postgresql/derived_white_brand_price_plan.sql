--DROP VIEW IF EXISTS dataset.derived_white_brand_price_plan;

CREATE VIEW dataset.derived_white_brand_price_plan AS
WITH processed_data AS (
    SELECT
        id,
        name,
        "pricePlanID",
        CASE
            WHEN name NOT LIKE '%Full%' THEN description
            ELSE unnest(string_to_array(description, E'\n'))
        END AS line
    FROM
        white_brand_price_plan
    WHERE
        "pricePlanID" <> 120001
        AND description IS NOT NULL
),
split_lines AS (
    SELECT
        id,
        name,
        "pricePlanID",
        CASE
            WHEN name NOT LIKE '%Full%' THEN trim(both ' ' FROM split_part(line, ' ', 1))
            ELSE trim(both ' ' FROM split_part(line, '-', 1))
        END AS PlanDesc,
        CASE
            WHEN name NOT LIKE '%Full%' THEN trim(both ' ' FROM split_part(line, ' ', 2))
            ELSE trim(both ' ' FROM split_part(line, '-', 2))
        END AS Bucket
    FROM
        processed_data
),
base_transformation AS (
    SELECT
        id,
        name,
        "pricePlanID" price_plan_id,
        CASE
            WHEN PlanDesc ~ '^\D' THEN NULL
            ELSE PlanDesc
        END AS plan_id,
        CASE
            WHEN PlanDesc ~ '^\d' THEN Bucket
            ELSE CASE
                     WHEN PlanDesc ~ '^[A-Za-z]' THEN PlanDesc
                     ELSE Bucket
                 END
        END AS bucket_new_name
    FROM
        split_lines
)
SELECT
    bt.bucket_new_name,
    bt.id,
    bt.name,
    CASE
        WHEN bt.plan_id IS NULL THEN
            COALESCE((SELECT dp.bundle_id
                     FROM dataset.derived_plans dp
                     WHERE dp.new_name = bt.bucket_new_name
                     LIMIT 1), 'None')
        ELSE bt.plan_id
    END AS plan_id,
    bt.price_plan_id
FROM
    base_transformation bt
ORDER BY
    bt.price_plan_id, bt.id;


