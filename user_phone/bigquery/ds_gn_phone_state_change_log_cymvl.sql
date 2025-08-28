CREATE TABLE data_eng_daniel.ds_gn_phone_state_change_log_cymvl AS
SELECT * FROM EXTERNAL_QUERY(
  "us.data_connection_cuymovil",
  """
SELECT *
from gn_phone_state_change_log_tmp
  """
);