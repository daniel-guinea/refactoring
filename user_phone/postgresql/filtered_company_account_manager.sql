CREATE VIEW dataset.filtered_company_account_manager AS
  SELECT id_company, id_user
  FROM (
    SELECT
      cam.company AS id_company,
      cam."user" AS id_user,
      ROW_NUMBER() OVER (PARTITION BY company ORDER BY id DESC) AS rn
    FROM public.company_account_manager cam
    WHERE cam."user" IS NOT NULL
      AND cam.company IS NOT NULL
  ) ranked
  WHERE rn = 1;