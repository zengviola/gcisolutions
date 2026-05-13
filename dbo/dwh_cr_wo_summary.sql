/****** Object:  View [rpt].[vw_novus_wp16_work_order_summary]    Script Date: 16/02/2026 9:04:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE
OR ALTER VIEW [dbo].[dwh__vw_novus_wp16_cr_wo_summary] AS -- WITH core AS (
--     SELECT
--
--         wo.sap_work_order_no,
--         wo.wo_address,
--         wo.wo_description,
--         wo.wo_create_dt,
--         wo.work_order_update_by,
-- 		stow.tow_reference_no,
-- --wo.wo_classification & stow.wo_classification: urgent/ongoing/... for WP17; labour activity type for WP16
--         stow.wo_classification,
-- 		stow.stow_appointment_start_date,
-- 		stow.stow_appointment_end_date,
--
--         --,wcrstow.subcon_rcti_no,
--         --wcrstow.wcr_update_dt,
--         --wcrstow.stow_amount,
--         --wcrstow.rcti_amount,
--         --wcrstow.total_rcti_amount
--
-- )
(
  SELECT
    wo.wo_link,
    wo.work_order_update_by,
    wo.cogc_wo,
    wo.gcis_work_order_number,
    wo.wo_create_dt,
    wo.wo_link_dev,
    stow.stow_link_dev,
    wo.wo_appointment_start_date,
    wo.wo_appointment_end_date,
    stow.novus_wo_id,
    stow.wo_status,
    stow.stow_status,
    stow.stow_link,
    stow.stow_appointment_start_date,
    stow.stow_appointment_end_date,
    stow.contractor_name,
    stow.stow_wo_subcon_tow_id,
    -- 	,core.novus_wo_id,
    --
    --     -- wo.work_order_id IS NOT GCIS Work Order Number
    --
    stow.gcis_stow_number,
    --
    --     -- stow.tow_reference_no IS NOT COGC Work Order Number
    --     stow_custom_field.value_text AS cogc_work_order_number
    -- 	,core.wo_status
    -- 	,core.stow_status
    --
    -- 	--[DON'T USE] wo_status/status_name: ready to claim...
    -- 	--,core.wo_status
    -- 	--,core.status_name
    wo.labour_activity_type,
    wo_update_dt,
    wo_effective_date,
    wo_original_completion_date,
    wo_revised_revised_completion_date,
    wo_actual_completion_date,
    cogc_wo_phase, 
    phase_start_date,
    phase_end_date,
--     wo_status_old,
--     wo_status_old_timestamp,
--     wo_status_new,
--     wo_audit_timestamp,
--     wo_status_difference_in_minutes,
--     wo_status_difference_in_days,
--     wo_status_change,
--     actual_start_date,
--     is_latest_row,
    --
    --     ,wo_task.category_name AS job_type
    --
    --
    --
    --     ,core.wo_address AS job_address,
    --     core.wo_description AS job_description
    --
    --     ,stow_item.buy_item_code AS stow_buy_item_code
    -- --	,COALESCE(rate.item_id, 'WP000.00.000') AS sor_code
    --
    --     ,stow_item.item_description AS item_description
    stow.stow_item_description AS boq_item_planned,
    stow.buy_item_code_description,
    --
    --
    -- --  ----- -- /**********quantity & rate at the stow level
    stow.planned_quantity
    -- --    TRY_CONVERT(DECIMAL(18,4), stow_item.quantity_completed) AS buy_quantity,
    -- --    TRY_CONVERT(DECIMAL(18,4), stow_item.rate_per_unit)     AS buy_rate,
    -- --    TRY_CONVERT(DECIMAL(18,4), stow_item.quantity_completed)
    -- --      * TRY_CONVERT(DECIMAL(18,4), stow_item.rate_per_unit) AS buy_total,
    --
    -- --    -- rcti amount
    -- --    TRY_CONVERT(DECIMAL(18,4), core.stow_amount) AS stow_amount_in_wcr,
    --
    -- --    -- rcti_qty with safe divide
    -- --    CASE
    -- --        WHEN TRY_CONVERT(DECIMAL(18,4), NULLIF(LTRIM(RTRIM(stow_item.quantity_completed)), '')) IS NULL
    -- --          OR TRY_CONVERT(DECIMAL(18,4), NULLIF(LTRIM(RTRIM(stow_item.quantity_completed)), '')) = 0
    -- --        THEN TRY_CONVERT(DECIMAL(18,4), core.rcti_amount)
    -- --        ELSE TRY_CONVERT(DECIMAL(18,4), core.rcti_amount)
    -- --             / TRY_CONVERT(DECIMAL(18,4), NULLIF(LTRIM(RTRIM(stow_item.quantity_completed)), ''))
    -- --    END AS rcti_qty,
    --
    -- --    core.total_rcti_amount,
    -- --[END OF DON'T USE]
    --
    -- --	rate.rate AS sor_rate,
    -- --	TRY_CONVERT(DECIMAL(18,4), stow_item.quantity_completed)
    -- --      * TRY_CONVERT(DECIMAL(18,4), rate.rate) AS sor_total,
    --
    -- ------------/**************SOR TOTAL
    -- --    CASE
    -- --        WHEN COALESCE(rate.item_id, 'WP000.00.000') = 'WP000.00.000'
    -- --            THEN CAST(1 AS DECIMAL(18,4))
    -- --        ELSE TRY_CONVERT(DECIMAL(18,4), stow_item.quantity_completed)
    -- --    END AS buy_quantity,
    --
    -- --    CASE
    -- --        WHEN COALESCE(rate.item_id, 'WP000.00.000') = 'WP000.00.000'
    -- --            THEN TRY_CONVERT(DECIMAL(18,4), stow_item.quantity_completed)
    -- --        ELSE TRY_CONVERT(DECIMAL(18,4), rate.rate)
    -- --    END AS sor_rate,
    --
    -- --    (
    -- --        CASE
    -- --            WHEN COALESCE(rate.item_id, 'WP000.00.000') = 'WP000.00.000'
    -- --                THEN CAST(1 AS DECIMAL(18,4))
    -- --            ELSE TRY_CONVERT(DECIMAL(18,4), stow_item.quantity_completed)
    -- --        END
    -- --    *
    -- --        CASE
    -- --            WHEN COALESCE(rate.item_id, 'WP000.00.000') = 'WP000.00.000'
    -- --                THEN TRY_CONVERT(DECIMAL(18,4), stow_item.quantity_completed)
    -- --            ELSE TRY_CONVERT(DECIMAL(18,4), rate.rate)
    -- --        END
    -- --    ) AS sor_total,
    --
    --
    --     --core.subcon_rcti_no,
    --
    --     ,CONVERT(
    --         varchar(20),
    --         TRY_CONVERT(datetime, NULLIF(LTRIM(RTRIM(core.wo_create_dt)), '')),
    --         113
    --     ) AS wo_create_dt_formatted
    --
    -- 		---- WCR update date (source assumed dd/MM/yyyy → style 103)
    --   --  ,TRY_CONVERT(datetime, NULLIF(LTRIM(RTRIM(core.wcr_update_dt)), ''), 103) AS wcr_update_dt,
    --   --  CONVERT(
    --   --      varchar(11),
    --   --      TRY_CONVERT(datetime, NULLIF(LTRIM(RTRIM(core.wcr_update_dt)), ''), 103),
    --   --      106
    --   --  ) AS wcr_update_dt_formatted,
  FROM
    dwh__vw_novus_wo_actual_as_rows AS wo
    FULL OUTER JOIN dwh__vw_novus_stow_details AS stow ON wo.novus_wo_id = stow.novus_wo_id
)
GO