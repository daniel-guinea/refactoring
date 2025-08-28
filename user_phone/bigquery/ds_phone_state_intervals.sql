CREATE OR REPLACE TABLE `impressive-hall-197914.data_eng_daniel.phone_state_intervals`
PARTITION BY valid_from
CLUSTER BY phone, valid_from
AS
WITH 
daily_last_state AS (
  SELECT 
    phone,
    DATE(change_date) as change_day,
    ARRAY_AGG(
      new_state 
      ORDER BY change_date DESC 
      LIMIT 1
    )[OFFSET(0)] as final_state_of_day,
    MAX(change_date) as last_change_time,
    COUNT(*) as changes_in_day
  FROM `data_eng_daniel.ds_gn_phone_state_change_log_bcknd`
  WHERE DATE(change_date) >= '2024-01-01'
  GROUP BY phone, change_day
),
intervals AS (
  SELECT 
    phone,
    final_state_of_day as state,
    change_day as valid_from,
    LEAD(change_day, 1, DATE('2101-01-01')) OVER (
      PARTITION BY phone 
      ORDER BY change_day
    ) as valid_to,
    changes_in_day,
    last_change_time
  FROM daily_last_state
)
select *
from intervals
where phone = '51915287013';
