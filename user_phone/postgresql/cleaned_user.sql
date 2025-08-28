--DROP VIEW IF EXISTS dataset.cleaned_user;

CREATE VIEW dataset.cleaned_user AS
  SELECT
    u.id,
    u."isActive",
    u.dni,
    u."userIdentificationType",
    u.name,
    u."lastName",
    u.gender,
    u.email,
    u."contactPhone",
    u.birthday,
    u.district,
    u.nationality,
    u.country,
    u."isTourist",
    TO_TIMESTAMP("createdAt" / 1000) AT TIME ZONE 'UTC' AS created_date,
    u."whiteBrand"
  FROM public."user" u
  WHERE 1=1
    AND u.dni <> '11111112'
    AND TRIM(UPPER(u.name)) <> 'DEMO'
    AND UPPER(u.name) !~ '(ABC|JDJD|PRUEB|NOMBRE|SIMULA|TEST)'
    AND NOT (
      CASE
        WHEN u.dni ~ '^[0-9]+$' THEN u.dni::BIGINT BETWEEN 60006500 AND 60007000
        ELSE FALSE
      END
    )
    --AND NOT (u.id IN (92995, 86217, 91014, 93831, 86787, 91101, 101284, 103247))
