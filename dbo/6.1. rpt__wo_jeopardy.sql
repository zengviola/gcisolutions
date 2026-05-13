CREATE OR ALTER VIEW [rpt].[rpt__vw_novus_jeopardy]
AS

-- WITH 
-- joined AS (
--     SELECT
--         fact.novus_wo_id,
--         TRY_CONVERT(INT, client_status.client_status_no) AS client_status_no_num, -- numeric for ordering
--         client_status.client_status                     AS client_status_text
--     FROM dwh__vw_novus_wp16_wo_summary AS fact
--     LEFT JOIN novus_dim_client_status_stow_status_mapping AS client_status
--         ON fact.stow_status = client_status.stow_status
-- ),
-- 
-- stow_status_cnt AS (
--     SELECT
--         gcis_stow_number,
--         COUNT(DISTINCT stow_status) AS status_cnt
--     FROM dwh__vw_novus_wp16_wo_summary
--     WHERE stow_status IS NOT NULL
--     GROUP BY gcis_stow_number
-- ),
-- 
-- ranked AS (
--   SELECT
--     joined.novus_wo_id,
--     --     joined.client_status_no_num,
--     --     joined.client_status_text,
--     ROW_NUMBER () OVER (
--       PARTITION BY joined.novus_wo_id
--       ORDER BY
--         /* Emulate DAX MIN: push NULLs last, then smallest number first */
--         CASE
--           WHEN joined.client_status_no_num IS NULL THEN
--             1
--           ELSE
--             0
--         END,
--         joined.client_status_no_num,
--         /* Emulate FIRSTNONBLANK: prefer non-NULL status text */
--         CASE
--           WHEN joined.client_status_text IS NULL THEN
--             1
--           ELSE
--             0
--         END,
--         joined.client_status_text
--     ) AS row_number
--   FROM
--     joined
-- ) 

SELECT
  /* TIME */
  stow_create_dt_qld,
  CASE
    WHEN stow_status = 'URGENT' 
        THEN DATEADD(HOUR, 2, stow_create_dt_qld)
    ELSE NULL
  END AS OnsiteDeadline,
  DATEDIFF(
    HOUR,
    CAST (SYSDATETIMEOFFSET () AT TIME ZONE 'E. Australia Standard Time' AS DATETIME),
    COALESCE(stow_appointment_start_date, DATEADD(HOUR, 2, stow_create_dt_qld))
  ) AS OverdueByHours,
  DATEDIFF(
    MINUTE,
    CAST (SYSDATETIMEOFFSET () AT TIME ZONE 'E. Australia Standard Time' AS DATETIME),
    COALESCE(stow_appointment_start_date, DATEADD(HOUR, 2, stow_create_dt_qld))
  ) AS OverdueByMinutes,
  CASE
    WHEN stow_appointment_start_date IS NULL THEN
      NULL
    ELSE
      (
        SELECT
          CONCAT (
            CASE
              WHEN total_minutes < 0 THEN
                'Start Overdue by '
              ELSE
                ''
            END,
            -- days
            CASE
              WHEN ABS(total_minutes) / 1440 = 0 THEN
                ''
              ELSE
                CONCAT (ABS(total_minutes) / 1440, 'd ')
            END,
            -- hours
            CASE
              WHEN (ABS(total_minutes) / 60) % 24 = 0 THEN
                ''
              ELSE
                CONCAT ((ABS(total_minutes) / 60) % 24, 'h ')
            END,
            -- minutes
            CASE
              WHEN ABS(total_minutes) % 60 = 0 THEN
                ''
              ELSE
                CONCAT (ABS(total_minutes) % 60, 'm')
            END
          )
        FROM
          (SELECT DATEDIFF(MINUTE, CAST (SYSDATETIMEOFFSET () AT TIME ZONE 'E. Australia Standard Time' AS DATETIME), stow_appointment_start_date) AS total_minutes) t
      )
  END AS TimeTillScheduledStartTime,
  --     CAST(SYSDATETIMEOFFSET() AT TIME ZONE 'E. Australia Standard Time' AS DATETIME) AS now,
  CASE
    WHEN stow_create_dt_qld IS NULL THEN
      NULL
    ELSE
      (
        SELECT
          CONCAT (
            CASE
              WHEN total_minutes < 0 THEN
                'Overdue by '
              ELSE
                ''
            END,
            -- days
            CASE
              WHEN ABS(total_minutes) / 1440 = 0 THEN
                ''
              ELSE
                CONCAT (ABS(total_minutes) / 1440, 'd ')
            END,
            -- hours
            CASE
              WHEN (ABS(total_minutes) / 60) % 24 = 0 THEN
                ''
              ELSE
                CONCAT ((ABS(total_minutes) / 60) % 24, 'h ')
            END,
            -- minutes
            CASE
              WHEN ABS(total_minutes) % 60 = 0 THEN
                ''
              ELSE
                CONCAT (ABS(total_minutes) % 60, 'm')
            END
          )
        FROM
          (
            SELECT
              DATEDIFF(MINUTE, CAST (SYSDATETIMEOFFSET () AT TIME ZONE 'E. Australia Standard Time' AS DATETIME), DATEADD(HOUR, 2, stow_create_dt_qld)) AS total_minutes
          ) t
      )
  END AS TimeTillOnsiteDeadline,
  /*For Jeopardy Dashboard WO level*/
  /*Time*/
    DATEDIFF(
      HOUR,
      CAST (SYSDATETIMEOFFSET () AT TIME ZONE 'E. Australia Standard Time' AS DATETIME),
      wo_appointment_start_date
  ) AS wo_OverdueByHours,
  
    CASE
      WHEN wo_appointment_start_date IS NULL THEN
        NULL
    ELSE
      (
        SELECT
          CONCAT (
            CASE
              WHEN total_minutes < 0 THEN
                'Start Overdue by '
              ELSE
                ''
            END,
            -- days
            CASE
              WHEN ABS(total_minutes) / 1440 = 0 THEN
                ''
              ELSE
                CONCAT (ABS(total_minutes) / 1440, 'd ')
            END,
            -- hours
            CASE
              WHEN (ABS(total_minutes) / 60) % 24 = 0 THEN
                ''
              ELSE
                CONCAT ((ABS(total_minutes) / 60) % 24, 'h ')
            END,
            -- minutes
            CASE
              WHEN ABS(total_minutes) % 60 = 0 THEN
                ''
              ELSE
                CONCAT (ABS(total_minutes) % 60, 'm')
            END
          )
        FROM
          (SELECT DATEDIFF(MINUTE, CAST (SYSDATETIMEOFFSET () AT TIME ZONE 'E. Australia Standard Time' AS DATETIME), wo_appointment_start_date) AS total_minutes) t
      )
    END AS wo_TimeTillScheduledStartTime,

    CASE
    WHEN wo_appointment_end_date IS NULL THEN
      NULL
    ELSE
      (
        SELECT
          CONCAT (
            CASE
              WHEN total_minutes < 0 THEN
                'Overdue by '
              ELSE
                ''
            END,
            -- days
            CASE
              WHEN ABS(total_minutes) / 1440 = 0 THEN
                ''
              ELSE
                CONCAT (ABS(total_minutes) / 1440, 'd ')
            END,
            -- hours
            CASE
              WHEN (ABS(total_minutes) / 60) % 24 = 0 THEN
                ''
              ELSE
                CONCAT ((ABS(total_minutes) / 60) % 24, 'h ')
            END,
            -- minutes
            CASE
              WHEN ABS(total_minutes) % 60 = 0 THEN
                ''
              ELSE
                CONCAT (ABS(total_minutes) % 60, 'm')
            END
          )
        FROM
          (SELECT DATEDIFF(MINUTE, CAST (SYSDATETIMEOFFSET () AT TIME ZONE 'E. Australia Standard Time' AS DATETIME), wo_appointment_end_date) AS total_minutes) t
      )

  END AS wo_TimeTillScheduledEndDate,
  fact.cogc_wo,
  fact.wo_link,
  fact.wo_create_dt,
  fact.wo_status,
  fact.wo_appointment_start_date,
  fact.wo_appointment_end_date,
  fact.wo_link_dev,
  /*For Jeopardy Dashboard STOW level*/
  fact.stow_link,
  fact.stow_link_dev,
  fact.gcis_work_order_number,
  fact.gcis_stow_number,
  fact.stow_status,
  --     fact.buy_item_code_description,
  --     fact.boq_item_planned,
  --     fact.planned_quantity,
  fact.stow_appointment_start_date,
  fact.stow_appointment_end_date,
  fact.labour_activity_type,
  --     fact.form_name,
  --     fact.form_create_time,
  --     fact.form_create_time_formatted,
  --     fact.form_link,
--   fact.work_order_update_by,

  --     fact.wo_create_by,
  --   fact.novus_wo_id,
  --   fact.contractor_name,
  --     fact.stow_wo_subcon_tow_id,
  fact.WorkPackage,
  fact.supervisor,
  fact.voc_actual_onsite_dt,
  --     client_status.client_status,
  --     client_status.client_status_no,
  --     ranked.client_status_text    AS client_status_wo_level,
  --     ranked.client_status_no_num  AS client_status_no_wo_level,
--   labour_activity.LabourActivityDescription,
--   labour_activity.WorkPackageCode,
  labour_activity.WorkPackageCategory,
  'Last Reload (Prod): ' + FORMAT (CAST (SYSDATETIMEOFFSET () AT TIME ZONE 'E. Australia Standard Time' AS DATETIME), 'dd-MMM-yyyy hh:mm tt', 'en-AU') AS LastReload
  
-- CASE
--     WHEN ssc.status_cnt <> 1 THEN 'Yes'
--     ELSE 'No'
-- END AS Button_Investigate

FROM
  dwh__vw_novus_wp16_wo_summary AS fact
  LEFT JOIN dwh__vw_novus_dim_labour_activity AS labour_activity ON fact.labour_activity_type = labour_activity.LabourActivityCode
--   LEFT JOIN novus_dim_client_status_stow_status_mapping AS client_status ON fact.stow_status = client_status.stow_status
--   LEFT JOIN stow_status_cnt ssc
--     ON ssc.gcis_stow_number = fact.gcis_stow_number
--   LEFT JOIN ranked ON ranked.novus_wo_id = fact.novus_wo_id
--   AND ranked.row_number = 1

WHERE 
/* Time constraint for DirectQuery performance (limit to past 48 hours) */
--   fact.wo_create_dt >= DATEADD(
--     HOUR,
--     -48,
--     CAST(SYSDATETIMEOFFSET() AT TIME ZONE 'E. Australia Standard Time' AS DATETIME)
--   )
  fact.wo_status NOT IN ('Paid', 'Cancelled', 'Complete')
  AND 
  fact.stow_status NOT IN ('Cancelled','Work Complete', 'Approved for Payment', 'Claim Submitted');
GO