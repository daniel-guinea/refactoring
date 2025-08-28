CREATE TABLE data_eng_daniel.ds_user_phone_brand AS
SELECT * FROM EXTERNAL_QUERY(
  "us.data_connection_cuymovil",
  """
  SELECT *
  FROM public.ds_user_phone_brand
  LIMIT 10
  """
);