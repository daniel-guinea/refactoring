CREATE VIEW dataset.cleaned_user_phone AS
WITH up AS (
  SELECT
    up.id,
    up."user",
    up.company,
    CASE
      WHEN TRIM(up.phone) = '' THEN NULL
      WHEN TRIM(up.phone) = '-DeletedByNewActivated' THEN NULL
      WHEN SUBSTR(TRIM(up.phone), 1, 4) = '5151' AND LENGTH(TRIM(up.phone)) = 13
        THEN SUBSTR(TRIM(up.phone), 3, 11)
      WHEN up.phone ~ '^[0-9]+$' THEN up.phone
      ELSE REGEXP_REPLACE(up.phone, '[^0-9]', '', 'g')
    END AS msisdn,
    up.phone,
    up.state,
    NULLIF(up."cardPackageID", '') AS "cardPackageID",
    NULLIF(up.imei, '') AS imei,
    up.note,
    TO_TIMESTAMP(up."activatedDate" / 1000) AT TIME ZONE 'UTC' AS "activatedDate",
    TO_TIMESTAMP(up."activatedDate" / 1000) AT TIME ZONE 'America/Lima' AS "activatedDatePeru",
    TO_TIMESTAMP(up."deactivatedDate" / 1000) AT TIME ZONE 'UTC' AS "deactivatedDate",
    CASE
      WHEN TO_TIMESTAMP(up."deactivatedDate" / 1000) AT TIME ZONE 'America/Lima' = '1969-12-31'::DATE
      THEN '2101-01-01'::DATE
      ELSE TO_TIMESTAMP(up."deactivatedDate" / 1000) AT TIME ZONE 'America/Lima'
    END AS "deactivatedDatePeru",
    TO_TIMESTAMP(up."blockedDate" / 1000) AT TIME ZONE 'UTC' AS "blockedDate",
    TO_TIMESTAMP(up."blockedDate" / 1000) AT TIME ZONE 'America/Lima' AS "blockedDatePeru",
    TO_TIMESTAMP(up."createdAt" / 1000) AT TIME ZONE 'America/Lima' AS "createdAt",
    TO_TIMESTAMP(up."updatedAt" / 1000) AT TIME ZONE 'America/Lima' AS "updatedAt"
  FROM public.user_phone up
)
SELECT *,
    ROW_NUMBER() OVER (
        PARTITION BY msisdn
        ORDER BY
            CASE WHEN "activatedDatePeru" = '1969-12-31' AND state = '7' THEN 0 ELSE 1 END,
            "activatedDatePeru" DESC,
            "deactivatedDatePeru" DESC,
            id DESC
    ) AS order_phone_activation
FROM up;

