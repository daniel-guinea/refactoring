CREATE VIEW dataset.derived_plans AS
SELECT
    CASE
        WHEN dp.operator = 'Airalo' THEN CONCAT('Z', '_', dp.plan_code)
        ELSE dp.plan_id
    END AS plan_id,
    dp.operator,
    dp.state,
    dp.sirt,
    dp.sirt_name,
    dp.plan_code,
    dp.plan_name,
    dp.days,
    dp.quantity,
    dp.unit,
    dp.bundle_id,
    dp.bundle_name,
    dp.new_name,
    dp.bundle_type
FROM
    dataset.d_plan AS dp;

