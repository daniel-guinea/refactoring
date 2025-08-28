CREATE VIEW dataset.filtered_company_customer_success_manager AS
  SELECT id_company, id_user
  FROM (
    SELECT
      ccsm.company AS id_company,
      ccsm."user" AS id_user,
      ROW_NUMBER() OVER (PARTITION BY company ORDER BY id DESC) AS rn
    FROM public.company_customer_success_manager ccsm
    WHERE ccsm."user" IS NOT NULL
      AND ccsm.company IS NOT NULL
  ) ranked
  WHERE rn = 1;