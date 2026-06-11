/* ================================================================
    Used to create rpt__vw_novus_jeopardy|rpt__vw_novus_wp16_wo_summary
================================================================ */
CREATE OR ALTER  VIEW [dwh].[dwh__vw_novus_wo_stow]
AS
(
  SELECT
    wo.wo_link,
    wo_link_dev,
    
    wo.work_order_update_by,
    wo.cogc_wo,
    wo.gcis_work_order_number,
    wo.wo_create_dt,
    
    wo.wo_appointment_start_date,
    wo.wo_appointment_end_date,
    wo.WorkPackage,
    /* ================================================================
    Form Attributes
    ================================================================ */
--     contact_person,

    stow.novus_wo_id,
    stow.wo_status,
    stow.stow_status,
    stow.stow_link,
    stow.stow_link_dev,
    stow.stow_appointment_start_date,
    stow.stow_appointment_end_date,
    stow.contractor_name,
    stow.stow_wo_subcon_tow_id,
    stow.supervisor,
    voc_actual_onsite_dt,
    stow_create_dt_qld,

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
    /* ================================================================
    Form Attributes
    ================================================================ */
--     form_header.form_name,
--     form_header.create_dt AS form_create_time,
--     TRY_CONVERT(datetime, form_header.create_dt, 127) AS form_create_time_formatted,
--     CASE
--       WHEN form_header.form_instance_id IS NULL
--         OR LTRIM(RTRIM(CAST (form_header.form_instance_id AS VARCHAR (50)))) = '' THEN
--         NULL
--       ELSE
--         CONCAT ('https://apex.ventia.com/ords/f?p=200001:315:714716843466262:::315:P315_FORM_INSTANCE_ID,P315_PAGE_FROM:', CAST (form_header.form_instance_id AS VARCHAR (50)), ',411')
--     END AS form_link
  FROM
    dwh.dwh__vw_novus_wo_cogc AS wo
    INNER JOIN dwh__vw_novus_stow AS stow ON wo.novus_wo_id = stow.novus_wo_id

--     LEFT JOIN dbo.novus_form_header AS form_header ON stow.gcis_stow_number = form_header.source_system_reference
);
GO

