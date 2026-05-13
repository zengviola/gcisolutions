CREATE
OR ALTER VIEW dbo.dwh__vw_novus_stow_duration AS (
    SELECT
        stow_create_by,
        stow_address,
        stow_create_dt_qld,
        stow.gcis_stow_number,
        stow.novus_wo_id,
        stow.wo_subcon_tow_id,
        stow.gcis_work_order_number,
        stow.stow_link,
        stow.stow_link_dev,
        stow.labour_activity_type,
        stow.wo_status,
        stow.stow_status,
        stow.stow_create_dt,
        stow.stow_appointment_start_date,
        stow.stow_appointment_end_date,
        stow.contractor_name,
        stow_custom_field.value_text AS cogc_work_order_number,
        COALESCE(stow.wo_subcon_tow_id, 'ODS STOW table needs updates') AS stow_wo_subcon_tow_id,
    stow_custom_field_voc.value_text AS voc_actual_onsite_dt,
        --wcrstow.wo_subcon_tow_id AS wcrstow_wo_subcon_tow_id,
        --------------------------------------------------------------
        -- wo
        --------------------------------------------------------------
        --     core.wo_address AS job_address,
        --     core.wo_description AS job_description,
        --------------------------------------------------------------
        -- wo_task ///if add, add to wo_details
        --------------------------------------------------------------
        job_type,
        supervisor,
        status_history.tow_status_old,
        status_history.tow_status_old_timestamp,
        status_history.tow_status_new,
        status_history.audit_timestamp AS stow_status_update_dt,
        CAST (
            (TRY_CONVERT (datetime2 (0), status_history.audit_timestamp, 103) AT TIME ZONE 'AUS Eastern Standard Time' AT TIME ZONE 'E. Australia Standard Time') AS datetime2 (0)    
    ) AS stow_update_dt_qld,
        ----------------------------------------------------------MINUTES---------------------------------------------------------------------
       
    CASE
      -- Branch 1: RCTI_PROCESSED -> duration from old to audit
      WHEN status_history.tow_status_new = 'RCTI_PROCESSED'
        AND TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.tow_status_old_timestamp)), ''), 103) IS NOT NULL
        AND TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.audit_timestamp)), ''), 103) IS NOT NULL THEN
        DATEDIFF(
          MINUTE,
          TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.tow_status_old_timestamp)), ''), 103),
          TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.audit_timestamp)), ''), 103)
        )
        -- Branch 2: This row is the latest old_ts for the STOW OR no timestamps exist -> audit to "now" (AUS Eastern)
      WHEN TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.tow_status_old_timestamp)), ''), 103) = (
          SELECT
            MAX(TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(sh2.tow_status_old_timestamp)), ''), 103))
          FROM
            dbo.novus_stow_status_history AS sh2
          WHERE
            sh2.wo_subcon_tow_id = stow.wo_subcon_tow_id
        )
        OR (
          SELECT
            MAX(TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(sh2.tow_status_old_timestamp)), ''), 103))
          FROM
            dbo.novus_stow_status_history AS sh2
          WHERE
            sh2.wo_subcon_tow_id = stow.wo_subcon_tow_id
        ) IS NULL THEN
        DATEDIFF(
          MINUTE,
          CAST (
            (TRY_CONVERT (datetime2 (0), status_history.audit_timestamp, 103) AT TIME ZONE 'AUS Eastern Standard Time' AT TIME ZONE 'E. Australia Standard Time') AS datetime2 (0)
          ),
          CAST (SYSDATETIMEOFFSET () AT TIME ZONE 'E. Australia Standard Time' AS datetime2 (0))
        )
        -- If computed diff < 1 minute but not NULL → force 1 minute
             
      WHEN DATEDIFF(
                    MINUTE,
                    COALESCE(
                        TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.tow_status_old_timestamp)), ''), 103),
                        TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(stow.stow_create_dt_qld)), ''), 103)          
          ),
                    TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.audit_timestamp)), ''), 103)        
        ) < 1        
        AND DATEDIFF(
                    MINUTE,
                    COALESCE(
                        TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.tow_status_old_timestamp)), ''), 103),
                        TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(stow.stow_create_dt_qld)), ''), 103)          
          ),
                    TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.audit_timestamp)), ''), 103)        
        ) IS NOT NULL THEN
                1      
      WHEN tow_status_old_timestamp IS NOT NULL        
        AND DATEDIFF(
                    MINUTE,
                    COALESCE(
                        TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.tow_status_old_timestamp)), ''), 103),
                        TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(stow.stow_create_dt_qld)), ''), 103)          
          ),
                    TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.audit_timestamp)), ''), 103)        
        ) >= 1 THEN
                DATEDIFF(
                    MINUTE,
                    COALESCE(
                        TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.tow_status_old_timestamp)), ''), 103),
                        TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(stow.stow_create_dt_qld)), ''), 103)          
          ),
                    TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.audit_timestamp)), ''), 103)        
        )         -- Otherwise use the actual diff between old → audit; if NULL fall back to 999
             
      ELSE
                COALESCE(
                    DATEDIFF(
                        MINUTE,
                        COALESCE(
                            TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.tow_status_old_timestamp)), ''), 103),
                            TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(stow.stow_create_dt_qld)), ''), 103)            
            ),
                        TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.audit_timestamp)), ''), 103)          
          ),
                    1        
        )    
    END AS status_difference_in_minutes,
    ------------------------------------------------------------------HOURS---------------------------------------------------------------------
    CASE
      -- Branch 1: RCTI_PROCESSED -> duration from old to audit
      WHEN status_history.tow_status_new = 'RCTI_PROCESSED'
        AND TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.tow_status_old_timestamp)), ''), 103) IS NOT NULL
        AND TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.audit_timestamp)), ''), 103) IS NOT NULL THEN
        CAST (
          DATEDIFF(
            MINUTE,
            TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.tow_status_old_timestamp)), ''), 103),
            TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.audit_timestamp)), ''), 103)
          ) / NULLIF(60.0, 0) AS DECIMAL (18, 4)
        )      
        ----HOUR 2.-------- //*If THIS row's old-timestamp is the latest for the STOW, use 'until now' logic.
             
      WHEN TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.tow_status_old_timestamp)), ''), 103) = (
          SELECT
                        MAX(TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(sh2.tow_status_old_timestamp)), ''), 103))          
          FROM
                        dbo.novus_stow_status_history sh2          
          WHERE
                        sh2.wo_subcon_tow_id = stow.wo_subcon_tow_id        
        )        
        OR (
                    SELECT
                        MAX(TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(sh2.tow_status_old_timestamp)), ''), 103))          
          FROM
                        dbo.novus_stow_status_history sh2          
          WHERE
                        sh2.wo_subcon_tow_id = stow.wo_subcon_tow_id        
        ) IS NULL THEN
        CAST (
                    1.0 *         
          
        DATEDIFF(
          MINUTE,
          CAST (
            (TRY_CONVERT (datetime2 (0), status_history.audit_timestamp, 103) AT TIME ZONE 'AUS Eastern Standard Time' AT TIME ZONE 'E. Australia Standard Time') AS datetime2 (0)
          ),
          CAST (SYSDATETIMEOFFSET () AT TIME ZONE 'E. Australia Standard Time' AS datetime2 (0))
        )
          
          / NULLIF(60.0, 0) AS DECIMAL (18, 4)
        )      
      WHEN DATEDIFF(
                    MINUTE,
                    COALESCE(
                        TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.tow_status_old_timestamp)), ''), 103),
                        TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(stow.stow_create_dt_qld)), ''), 103)          
          ),
                    TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.audit_timestamp)), ''), 103)        
        ) < 1         
        AND DATEDIFF(
                    HOUR,
                    COALESCE(
                        TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.tow_status_old_timestamp)), ''), 103),
                        TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(stow.stow_create_dt_qld)), ''), 103)          
          ),
                    TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.audit_timestamp)), ''), 103)        
        ) IS NOT NULL THEN
        --         666
        0.01          
        ----------- HOUR3: 📝 A -> B AND > 1M:------------------------------------
               
      WHEN tow_status_old_timestamp IS NOT NULL        
        AND DATEDIFF(
                    MINUTE,
                    COALESCE(
                        TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.tow_status_old_timestamp)), ''), 103),
                        TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(stow.stow_create_dt_qld)), ''), 103)          
          ),
                    TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.audit_timestamp)), ''), 103)        
        ) >= 1 THEN
                CAST (
                    1.0 *         
          
          DATEDIFF(
                      MINUTE,
                      COALESCE(
                          TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.tow_status_old_timestamp)), ''), 103),
                          TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(stow.stow_create_dt_qld)), ''), 103)          
            )
            
            ,
                      TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.audit_timestamp)), ''), 103)        
          ) / NULLIF(60.0, 0) AS DECIMAL (18, 4)  
        )
        --                 DATEDIFF(
        --                     HOUR,
        --                     COALESCE(
        --                         TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.tow_status_old_timestamp)), ''), 103),
        --                         TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(stow.stow_create_dt_qld)), ''), 103)          
        --           ),
        --                     TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.audit_timestamp)), ''), 103)        
        --         )        
        --HOUR-------------------//*************** -> DRAFT
             
      ELSE
        --           999
        0.01            
    END AS status_difference_in_hours,
        ----------------------------------------------------------DAYS---------------------------------------------------------------------
       
    CASE
      -- Branch 1: RCTI_PROCESSED -> duration from old to audit
      WHEN status_history.tow_status_new = 'RCTI_PROCESSED'
        AND TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.tow_status_old_timestamp)), ''), 103) IS NOT NULL
        AND TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.audit_timestamp)), ''), 103) IS NOT NULL THEN
        CAST (
          DATEDIFF(
            MINUTE,
            TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.tow_status_old_timestamp)), ''), 103),
            TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.audit_timestamp)), ''), 103)
          ) / NULLIF(1440.0, 0) AS DECIMAL (18, 4)
        )
        -------DAY.1.-------/**💡 If THIS row's old-timestamp is the latest for the STOW, use 'until now' logic.
             
      WHEN TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.tow_status_old_timestamp)), ''), 103) = (
                    SELECT
                        MAX(TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(sh2.tow_status_old_timestamp)), ''), 103))          
          FROM
                        dbo.novus_stow_status_history AS sh2          
          WHERE
                        sh2.wo_subcon_tow_id = stow.wo_subcon_tow_id        
        )        
        OR (
                    SELECT
                        MAX(TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(sh2.tow_status_old_timestamp)), ''), 103))          
          FROM
                        dbo.novus_stow_status_history AS sh2          
          WHERE
                        sh2.wo_subcon_tow_id = stow.wo_subcon_tow_id        
        ) IS NULL THEN
        --                 -- returns days as decimal; NULL if denominator is 0
        CAST (
                    1.0 * 
          
        DATEDIFF(
          MINUTE,
          CAST (
            (TRY_CONVERT (datetime2 (0), status_history.audit_timestamp, 103) AT TIME ZONE 'AUS Eastern Standard Time' AT TIME ZONE 'E. Australia Standard Time') AS datetime2 (0)
          ),
          CAST (SYSDATETIMEOFFSET () AT TIME ZONE 'E. Australia Standard Time' AS datetime2 (0))
        )
          
           / NULLIF(1440.0, 0) -- 1440 minutes per day; NULLIF prevents divide-by-zero
                    AS DECIMAL (18, 4)        
        )
        -- If computed diff < 1 minute but not NULL → force 1 minute
             
      WHEN DATEDIFF(
                    MINUTE,
                    COALESCE(
                        TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.tow_status_old_timestamp)), ''), 103),
                        TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(stow.stow_create_dt_qld)), ''), 103)          
          ),
                    TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.audit_timestamp)), ''), 103)        
        ) < 1        
        AND DATEDIFF(
                    MINUTE,
                    COALESCE(
                        TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.tow_status_old_timestamp)), ''), 103),
                        TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(stow.stow_create_dt_qld)), ''), 103)          
          ),
                    TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.audit_timestamp)), ''), 103)        
        ) IS NOT NULL THEN
        --                 0.01      
        0.0007         ---- 📝 A -> B AND > 1
             
      WHEN tow_status_old_timestamp IS NOT NULL        
        AND DATEDIFF(
                    DAY,
                    COALESCE(
                        TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.tow_status_old_timestamp)), ''), 103),
                        TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(stow.stow_create_dt_qld)), ''), 103)          
          ),
                    TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.audit_timestamp)), ''), 103)        
        ) >= 1 THEN
                CAST (
                    1.0 *         DATEDIFF(
                      MINUTE,
                      COALESCE(
                          TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.tow_status_old_timestamp)), ''), 103),
                          TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(stow.stow_create_dt_qld)), ''), 103)          
            ),
                      TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.audit_timestamp)), ''), 103)        
          ) / NULLIF(1440.0, 0) -- 1440 minutes per day; NULLIF prevents divide-by-zero
                    AS DECIMAL (18, 4)  
        )
        --                       DATEDIFF(
        --                           DAY,
        --                           COALESCE(
        --                               TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.tow_status_old_timestamp)), ''), 103),
        --                               TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(stow.stow_create_dt_qld)), ''), 103)          
        --                 ),
        --                           TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.audit_timestamp)), ''), 103)        
        --               )
               
        -- -> DRAFT
             
      ELSE
                0.001         --           DATEDIFF(
                --             MINUTE,
                --
                --               TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.tow_status_old_timestamp)), ''), 103),
                --
                --
                --             TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.audit_timestamp)), ''), 103))
           
    END AS status_difference_in_days,
        -- -----------------------------------------------------DAYS-------------------------------------------------------------
        --     CASE
        --       -- If computed diff < 1 day but not NULL → force 1 day
        --       WHEN DATEDIFF(
        --           DAY,
        --           COALESCE(
        --             TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.tow_status_old_timestamp)), ''), 103),
        --             TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(stow.stow_create_dt_qld)), ''), 103)
        --           ),
        --           TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.audit_timestamp)), ''), 103)
        --         ) < 0.1
        --         AND TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.audit_timestamp)), ''), 103) IS NOT NULL THEN
        --         0.1
        --
        --       -- If THIS row's old-timestamp is the latest for the STOW, use 'until now' logic.
        --       WHEN TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.tow_status_old_timestamp)), ''), 103) = (
        --           SELECT
        --             MAX(TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(sh2.tow_status_old_timestamp)), ''), 103))
        --           FROM
        --             dbo.novus_stow_status_history AS sh2
        --           WHERE
        --             sh2.wo_subcon_tow_id = stow.wo_subcon_tow_id
        --         )
        --         OR (
        --           SELECT
        --             MAX(TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(sh2.tow_status_old_timestamp)), ''), 103))
        --           FROM
        --             dbo.novus_stow_status_history AS sh2
        --           WHERE
        --             sh2.wo_subcon_tow_id = stow.wo_subcon_tow_id
        --         ) IS NULL THEN
        --         DATEDIFF(
        --           DAY,
        --           TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(audit_timestamp)), ''), 103),
        --           CAST (((SYSUTCDATETIME () AT TIME ZONE 'UTC') AT TIME ZONE 'E. Australia Standard Time') AS datetime2)
        --         )
        --
        --         -- Otherwise use the actual diff between old → audit in days
        --       ELSE
        --         DATEDIFF(
        --           DAY,
        --           COALESCE(
        --             TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.tow_status_old_timestamp)), ''), 103),
        --             TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(stow.stow_create_dt_qld)), ''), 103)
        --           ),
        --           TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(status_history.audit_timestamp)), ''), 103)
        --         )
        --     END AS status_difference_in_days,
        REPLACE(CONCAT (status_history.tow_status_old, ' -> ', status_history.tow_status_new), '_', ' ') AS stow_status_change,
            ROW_NUMBER () OVER (PARTITION BY gcis_stow_number ORDER BY audit_timestamp, tow_status_old_timestamp ASC) AS status_no,
        labour_activity.*     -- WCR update date (source assumed dd/MM/yyyy → style 103),
        --     TRY_CONVERT (datetime, NULLIF(LTRIM(RTRIM(core.wcr_update_dt)), ''), 103) AS wcr_update_dt,
        --     CONVERT (
        --       VARCHAR (11),
        --       TRY_CONVERT (datetime, NULLIF(LTRIM(RTRIM(core.wcr_update_dt)), ''), 103),
        --       106
        --     ) AS wcr_update_dt_formatted,
     
  FROM
        dbo.stg__vw_novus_stow AS stow    
    LEFT JOIN dwh__vw_novus_dim_labour_activity AS labour_activity ON stow.labour_activity_type = labour_activity.LabourActivityCode    
    LEFT JOIN dbo.novus_stow_custom_field AS stow_custom_field ON stow.wo_subcon_tow_id = stow_custom_field.wo_subcon_tow_id    
    AND stow_custom_field.field_name = 'COGC WORK ORDER NUMBER'  
    LEFT JOIN dbo.novus_stow_custom_field AS stow_custom_field_voc ON stow.wo_subcon_tow_id = stow_custom_field_voc.wo_subcon_tow_id
    AND stow_custom_field.field_name = 'VOC_Actual On-Site Date and Time'  
    LEFT JOIN dbo.novus_stow_status_history AS status_history ON status_history.wo_subcon_tow_id = stow.wo_subcon_tow_id
);
GO