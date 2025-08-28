--drop VIEW public.ds_user_phone_brand;
--drop table public.ds_user_phone_brand;

CREATE TABLE public.ds_user_phone_brand AS  --[2025-08-26 06:14:34] 355,415 rows affected in 22 s 121 ms
WITH
derived_plans AS (
    SELECT * FROM dataset.derived_plans
),
--derived_white_brand_price_plan AS (
--    SELECT * FROM dataset.derived_white_brand_price_plan
--),
derived_subscriptions AS (
    SELECT * FROM dataset.derived_subscriptions
),
cleaned_user AS (
    SELECT * FROM dataset.cleaned_user --limit 19
),
cleaned_user_phone AS (
    SELECT * FROM dataset.cleaned_user_phone --where id = 359437-- 1000
),
filtered_company_account_manager AS (
    SELECT * FROM dataset.filtered_company_account_manager
),
filtered_company_customer_success_manager AS (
    SELECT * FROM dataset.filtered_company_customer_success_manager
),
cleaned_plans AS (
    SELECT DISTINCT operator, plan_id, plan_name
    --FROM dataset.d_plan
    FROM derived_plans
),
invoices_plan_perusim AS (
SELECT DISTINCT ON (userid, "SUBID", msisdn)
    userid,
    "SUBID",
    msisdn,
    items AS id__plan_ipp,
    plan AS plan_name_ipp
--FROM dataset."invoices_PeruSIM"
FROM public.ds_invoices_perusim
WHERE type = 'Plan'
ORDER BY userid, "SUBID", msisdn, purchase DESC
),
up AS (
-- Líneas NO corporativas
SELECT
    'N' as phone_line_type,
    u."whiteBrand",
    up.id AS user_phone_id,
    up.state,
    up."cardPackageID",
    up.imei,
    up.msisdn,
    up."activatedDatePeru"::DATE AS activateddateperu,
    up."activatedDatePeru"::TIME AS activatedtimeperu,
    up."deactivatedDatePeru"::DATE AS deactivateddateperu,
    up."deactivatedDatePeru"::TIME AS deactivatedtimeperu,
    up."blockedDatePeru"::DATE AS blockeddateperu,
    up."blockedDatePeru"::TIME AS blockedtimeperu,
    up."user" AS user_id,
    u."isActive" AS user_is_active,
    u.dni AS user_doc_nro,
    u."userIdentificationType" AS user_doc_type,
    u.name AS user_name,
    u."lastName" AS user_lastname,
    u.gender AS user_gender,
    u.email AS user_email,
    u."contactPhone" AS user_contactphone,
    u.birthday AS user_birthday,
    u.district AS user_district,
    u.nationality AS user_nationality,
    u.country AS user_country,
    u."isTourist" AS user_is_tourist,
    u.created_date AS user_createddate,
    NULL::INTEGER AS company_id,
    NULL::BOOLEAN AS company_is_active,
    NULL::TEXT AS company_ruc,
    NULL::INTEGER AS company_type,
    NULL::TEXT AS company_name,
    NULL::TEXT AS company_email,
    NULL::TEXT AS company_tradename,
    NULL::TEXT AS company_district,
    NULL::TEXT AS company_province,
    NULL::TEXT AS company_region,
    NULL::BIGINT AS company_createddate,
    s."bundleIds" AS plan_id,
    up.note,
    up."createdAt" AS createddatetimeperu,
    up."updatedAt" AS updateddatetimeperu
FROM cleaned_user_phone up
INNER JOIN cleaned_user u ON u.id = up."user"
LEFT JOIN derived_subscriptions s
    ON s."userPhone" = up.id
    AND s.tipo = 'persona'
WHERE up.company IS NULL OR up.company IN (0, -1)
--and up.id < 100

UNION ALL

-- Líneas corporativas
SELECT
    'C' as phone_line_type,
    c."whiteBrand",
    up.id AS user_phone_id,
    up.state,
    up."cardPackageID",
    up.imei,
    up.msisdn,
    up."activatedDatePeru"::DATE AS activateddateperu,
    up."activatedDatePeru"::TIME AS activatedtimeperu,
    up."deactivatedDatePeru"::DATE AS deactivateddateperu,
    up."deactivatedDatePeru"::TIME AS deactivatedtimeperu,
    up."blockedDatePeru"::DATE AS blockeddateperu,
    up."blockedDatePeru"::TIME AS blockedtimeperu,
    up."user" AS user_id,
    NULL::BOOLEAN AS user_is_active,
    NULL::TEXT AS user_doc_nro,
    NULL::INTEGER AS user_doc_type,
    NULL::TEXT AS user_name,
    NULL::TEXT AS user_lastname,
    NULL::INTEGER AS user_gender,
    NULL::TEXT AS user_email,
    NULL::TEXT AS user_contactphone,
    NULL::TEXT AS user_birthday,
    NULL::TEXT AS user_district,
    NULL::TEXT AS user_nationality,
    NULL::INTEGER AS user_country,
    NULL::BOOLEAN AS user_is_tourist,
    NULL::timestamp AS user_createddate,
    up.company AS company_id,
    c."isActive" AS company_is_active,
    c.ruc AS company_ruc,
    c."companyType" AS company_type,
    c."businessName" AS company_name,
    c.email AS company_email,
    c."tradeName" AS company_tradename,
    c.district AS company_district,
    c.province AS company_province,
    c.region AS company_region,
    c."createdAt" AS company_createddate,
    s."bundleIds" AS plan_id,
    up.note,
    up."createdAt" AS createddatetimeperu,
    up."updatedAt" AS updateddatetimeperu
FROM cleaned_user_phone up
INNER JOIN public.company c ON c.id = up.company
LEFT JOIN derived_subscriptions s
    ON s."userPhone"= up.id
    AND s.tipo <> 'persona'
WHERE up.company IS NOT NULL AND up.company NOT IN (0, -1)
),
user_phone_base AS (
SELECT
    up.phone_line_type,
    CASE
        WHEN up.company_id = '9' THEN
            CASE
                WHEN up.msisdn IN ('51915322927','51915324056','51915323021') THEN 'TPI'
                WHEN up.msisdn IN ('51915179355','51915112881','51915164236','51915323952','51915324058','51915328277','51915328303') THEN 'IoT'
                WHEN up.plan_id IN ('12348','12349','12350','12354','12366','12367','12368','12373','12374','12375') THEN 'IoT'
                WHEN up.plan_id IN ('12372','12417') THEN 'TPI'
                WHEN up.note LIKE '%incacel%' THEN 'IoT'
                ELSE ct.description
            END
        WHEN up."whiteBrand" = 1 AND up.company_type IS NULL THEN 'Cuy B2C'
        WHEN up."whiteBrand" = 1 AND up.company_type = 0 THEN 'Cuy | Guinea'
        WHEN up."whiteBrand" = 1 AND up.company_type = 1 THEN 'IoT'
        WHEN up."whiteBrand" = 1 AND up.company_type = 3 THEN 'Cuy B2B'
        WHEN up."whiteBrand" = 1 AND up.company_type = 8 THEN 'Cuy | Dealer'
        WHEN up."whiteBrand" = 1 AND up.company_type = 9 THEN 'retirado'
        WHEN up."whiteBrand" = 1 AND up.company_type = 4 THEN 'prueba'
        WHEN up."whiteBrand" = 2 THEN 'Wings'
        WHEN up."whiteBrand" = 3 THEN 'PeruSIM'
        WHEN up."whiteBrand" = 5 THEN 'Inka Móvil'
        WHEN up."whiteBrand" = 6 THEN 'Airalo'
        WHEN up."whiteBrand" = 7 THEN 'eXIM'
        WHEN up."whiteBrand" = 19 THEN 'Universitario de Deportes'
        WHEN up."whiteBrand" = 22 THEN 'eXIM (no usar)'
        ELSE ct.description
    END AS brand,
    up."whiteBrand",
    wb.name AS whitebrand_name,
    up.user_phone_id,
    up.state,
    up."cardPackageID",
    up.imei,
    up.msisdn,
    up.activateddateperu,
    up.activatedtimeperu,
    up.deactivateddateperu,
    up.deactivatedtimeperu,
    up.blockeddateperu,
    up.blockedtimeperu,
    up.user_id,
    up.user_is_active,
    up.user_doc_nro,
    up.user_doc_type AS doc_type__user,
    up.user_name,
    up.user_lastname,
    up.user_gender,
    up.user_email,
    up.user_contactphone,
    up.user_birthday,
    up.user_district,
    up.user_nationality,
    up.user_country,
    up.user_is_tourist,
    up.user_createddate,
    up.company_id,
    up.company_is_active,
    up.company_ruc,
    up.company_type,
    ct.description AS company_type_desc,
    up.company_name,
    up.company_email,
    up.company_tradename,
    up.company_district,
    up.company_province,
    up.company_region,
    up.company_createddate,
    up.plan_id,
    p.plan_name,
    CASE
        WHEN up.phone_line_type = 'N' THEN NULL
        WHEN user_customer_success_manager.id > 0 THEN UPPER(TRIM(user_customer_success_manager.name))
        ELSE 'Sin Customer Success Manager'
    END AS customer_success_manager,
    CASE
        WHEN up.phone_line_type = 'N' THEN NULL
        WHEN user_account_manager.id > 0 THEN UPPER(TRIM(user_account_manager.name))
        ELSE 'Sin Account Manager'
    END AS account_manager,
    up.note,
    up.createddatetimeperu,
    up.updateddatetimeperu
FROM up
INNER JOIN public.white_brand wb ON wb.id = up."whiteBrand"
LEFT JOIN public.company_type ct ON ct.id = up.company_type
LEFT JOIN cleaned_plans p ON p.plan_id = up.plan_id
LEFT JOIN filtered_company_account_manager cam ON cam.id_company = up.company_id
LEFT JOIN cleaned_user user_account_manager ON cam.id_user = user_account_manager.id
LEFT JOIN filtered_company_customer_success_manager ccsm ON ccsm.id_company = up.company_id
LEFT JOIN cleaned_user user_customer_success_manager ON ccsm.id_user = user_customer_success_manager.id
)

SELECT
    upb.phone_line_type,
    upb.brand,
    upb."cardPackageID",
    upb."whiteBrand",
    upb.whitebrand_name,
    upb.user_phone_id,
    upb.state,
    upb.imei,
    upb.msisdn,
    upb.activateddateperu,
    upb.activatedtimeperu,
    upb.deactivateddateperu,
    upb.deactivatedtimeperu,
    upb.blockeddateperu,
    upb.blockedtimeperu,
    upb.user_id,
    upb.user_is_active,
    upb.user_doc_nro,
    upb.doc_type__user,
    upb.user_name,
    upb.user_lastname,
    upb.user_gender,
    upb.user_email,
    upb.user_contactphone,
    upb.user_birthday,
    upb.user_district,
    upb.user_nationality,
    upb.user_country,
    upb.user_is_tourist,
    upb.user_createddate,
    upb.company_id,
    upb.company_is_active,
    upb.company_ruc,
    upb.company_type,
    upb.company_type_desc,
    upb.company_name,
    upb.company_email,
    upb.company_tradename,
    upb.company_district,
    upb.company_province,
    upb.company_region,
    upb.company_createddate,
    COALESCE(ipp.id__plan_ipp, upb.plan_id) AS id__plan,
    COALESCE(ipp.plan_name_ipp, upb.plan_name) AS plan_name,
    upb.customer_success_manager,
    upb.account_manager,
    upb.note,
    upb.createddatetimeperu,
    upb.updateddatetimeperu,
    NULL::TEXT AS remark
FROM user_phone_base upb
LEFT JOIN invoices_plan_perusim ipp
       ON ipp.userid::INTEGER = upb.user_id
      AND ipp."SUBID"::INTEGER = upb.user_phone_id
      AND ipp.msisdn = upb.msisdn;
