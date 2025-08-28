CREATE OR REPLACE PROCEDURE `impressive-hall-197914.data_eng_daniel.sp_update_phone_states`()
BEGIN
  DECLARE last_process_date DATE;
  DECLARE new_records INT64;
  
  -- Ultima fecha procesada
  SET last_process_date = (
    SELECT MAX(valid_from) 
    FROM `impressive-hall-197914.data_eng_daniel.phone_state_intervals`
    WHERE valid_from < DATE('2101-01-01')  -- Excluir fecha dummy
  );
  
  -- Contar nuevos registros
  SET new_records = (
    SELECT COUNT(*)
    FROM `data_eng_daniel.ds_gn_phone_state_change_log_bcknd`
    WHERE DATE(change_date) > last_process_date
  );
  
  IF new_records > 0 THEN
    
    --historia de intervalos desde penultima ejecución
    CREATE TEMP TABLE new_intervals AS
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
      WHERE DATE(change_date) > last_process_date --aca es la penultima
      GROUP BY phone, change_day
    )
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
    FROM daily_last_state;
    
    -- Actualizar valid_to del último registro existente por cada phonr con cambios
    UPDATE `impressive-hall-197914.data_eng_daniel.phone_state_intervals` t
    SET valid_to = (
      SELECT MIN(valid_from)
      FROM new_intervals n
      WHERE n.phone = t.phone
    )
    WHERE valid_to = DATE('2101-01-01')
      AND phone IN (SELECT DISTINCT phone FROM new_intervals);
    
    -- Insertar nuevos intervalos
    INSERT INTO `impressive-hall-197914.data_eng_daniel.phone_state_intervals`
    SELECT * FROM new_intervals;
    
    /*
    INSERT INTO `impressive-hall-197914.data_eng_daniel.update_log` (
      table_name, 
      update_time, 
      records_added,
      last_date_processed
    )
    VALUES (
      'phone_state_intervals',
      CURRENT_DATETIME(),
      new_records,
      (SELECT MAX(valid_from) FROM new_intervals)
    );
    */
  END IF;
END;

