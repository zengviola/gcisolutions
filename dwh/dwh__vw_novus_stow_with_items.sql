/* ================================================================
    SHOULD ONLY BE Used by STOW EOM (stg__vw_novus_wcr_stow_monthly) 
================================================================ */
CREATE OR ALTER VIEW dwh.dwh__vw_novus_stow_with_items_and_wcr 
AS 
(
  SELECT
    /* TIME */
    stow_create_by,
    stow_update_dt_syd,
    stow_update_dt_qld,
    /* ================================================================
    STOW Attributes
    ================================================================ */
    stow.region_name,
    parent_work_order_type,
    stow_address,
    stow_create_dt_qld,
    stow.gcis_stow_number,
    stow.novus_wo_id,
    stow.wo_subcon_tow_id,
    stow.gcis_work_order_number,
    stow.stow_link,
    stow.stow_link_dev,
    labour_activity_type,
    stow.wo_status,
    stow.stow_status,
    stow.contractor_name,
    supervisor,
    stow_start_date,
--     stow_custom_field.value_text AS cogc_work_order_number,
--     stow_custom_field_voc.value_text AS voc_actual_onsite_dt,
--     stow.stow_create_dt,
    stow.stow_appointment_start_date,
    stow.stow_appointment_end_date,
    stow_issued_on,
    stow_issued_by,
    stow_invoiced_value,
    stow_due_date,
    job_type,
    stow_eta,
    stow_etr,
    stow_latitude,
    stow_longitude,
    /* ================================================================
    STOW Attributes
--  ================================================================ */
    CONCAT (stow_item.buy_item_code, ' - ', stow_item.item_description) AS buy_item_code_description,
--     COALESCE(stow.wo_subcon_tow_id, 'ODS STOW table needs updates') AS stow_wo_subcon_tow_id,
    

--     --------------------------------------------------------------
--     -- wo
--     --------------------------------------------------------------
--     --     core.wo_address AS job_address,
--     --     core.wo_description AS job_description,
--     --------------------------------------------------------------
--     -- wo_task ///if add, add to wo_details
--     --------------------------------------------------------------
-- --     stow_item.buy_item_code AS stow_buy_item_code,
-- --     stow_item.item_description AS stow_item_description,
--     COALESCE(rate.item_id, 'WP000.00.000') AS stow_sell_sor_code,
--     --'Not in ODS' AS item_type
--     --------------------------------------------------------------
--     ---stow_sell_item_description
--     --------------------------------------------------------------
--     --'No Need' AS sor_item,

--     --rate.rate AS stow_sell_sor_rate,
    

--     /* ================================================================
--     Rate Attributes
--     ================================================================ */
-- --     CASE
-- --       WHEN rate_mapping.buy_item_id IS NULL THEN
-- --         'No match in novus_ods_rate_map table'
-- --       ELSE
-- --         rate_mapping.buy_item_id
-- --     END AS rate_map_match_status,
--     CASE
--       WHEN buy_item_id IS NOT NULL
--         AND form.quantity IS NOT NULL THEN
--         TRY_CONVERT (DECIMAL (18, 4), form.quantity) * TRY_CONVERT (DECIMAL (18, 4), rate.rate)
--       ELSE
--         NULL
--     END AS sor_total,
-- --     /* ================================================================
-- --     Form Attributes
-- --     ================================================================ */
-- --     form.*
--     
/* ================================================================
    BOQ Attributes For STOW EOM report
================================================================ */
    --------------------------------------------------------------
    -- Designed BOQ
    --------------------------------------------------------------
-- --     TRY_CONVERT (DECIMAL (18, 4), stow_item.quantity_design) AS planned_quantity,
-- --     TRY_CONVERT (DECIMAL (18, 4), stow_item.quantity_design) * TRY_CONVERT (DECIMAL (18, 4), stow_item.rate_per_unit) AS design_value,
    --------------------------------------------------------------
    -- Approved BOQ
    --------------------------------------------------------------
    TRY_CONVERT (DECIMAL (18, 4), stow_item.rate_per_unit) AS buy_rate,
-- --     TRY_CONVERT (DECIMAL (18, 4), stow_item.quantity_approved) AS approved_quantity,
    TRY_CONVERT (DECIMAL (18, 4), stow_item.quantity_approved) * TRY_CONVERT (DECIMAL (18, 4), stow_item.rate_per_unit) AS approved_value,
    --------------------------------------------------------------
    -- Completed BOQ
    --------------------------------------------------------------
--     -- Completed BOQ     --[Don't Use] didn't consider the unidentified items
    TRY_CONVERT (DECIMAL (18, 4), stow_item.quantity_completed) AS completed_quantity,
    -- BOQ Completed BUY VALUE 
    TRY_CONVERT (DECIMAL (18, 4), stow_item.quantity_completed) * TRY_CONVERT (DECIMAL (18, 4), stow_item.rate_per_unit) AS completed_buy_value,
-- --     CASE
-- --       WHEN stow_item.buy_item_code IS NULL THEN
-- --         NULL
-- --       ELSE
-- --         CASE
-- --           WHEN COALESCE(rate.item_id, 'WP000.00.000') = 'WP000.00.000' THEN
-- --             CAST (1 AS DECIMAL (18, 4))
-- --           ELSE
-- --             TRY_CONVERT (DECIMAL (18, 4), stow_item.quantity_completed)
-- --         END
-- --     END AS completed_quantity,
-- --     CASE
-- --       WHEN COALESCE(rate.item_id, 'WP000.00.000') = 'WP000.00.000' THEN
-- --         TRY_CONVERT (DECIMAL (18, 4), stow_item.quantity_completed)
-- --       ELSE
-- --         TRY_CONVERT (DECIMAL (18, 4), stow_item.rate_per_unit)
-- --     END AS buy_rate,
--     CASE
--       WHEN COALESCE(rate.item_id, 'WP000.00.000') = 'WP000.00.000' THEN
--         CAST (1 AS DECIMAL (18, 4))
--       ELSE
--         TRY_CONVERT (DECIMAL (18, 4), stow_item.quantity_completed)
--     END *
--     CASE
--       WHEN COALESCE(rate.item_id, 'WP000.00.000') = 'WP000.00.000' THEN
--         TRY_CONVERT (DECIMAL (18, 4), stow_item.quantity_completed)
--       ELSE
--         TRY_CONVERT (DECIMAL (18, 4), stow_item.rate_per_unit)
--     END AS completed_value,
-- --     ----------/**************SOR TOTAL
-- --     CASE
-- --       WHEN COALESCE(rate.item_id, 'WP000.00.000') = 'WP000.00.000' THEN
-- --         TRY_CONVERT (DECIMAL (18, 4), stow_item.quantity_completed)
-- --       ELSE
-- --         TRY_CONVERT (DECIMAL (18, 4), rate.rate)
-- --     END AS stow_sell_sor_rate,
-- --     (
-- --       CASE
-- --         WHEN COALESCE(rate.item_id, 'WP000.00.000') = 'WP000.00.000' THEN
-- --           CAST (1 AS DECIMAL (18, 4))
-- --         ELSE
-- --           TRY_CONVERT (DECIMAL (18, 4), stow_item.quantity_completed)
-- --       END *
-- --       CASE
-- --         WHEN COALESCE(rate.item_id, 'WP000.00.000') = 'WP000.00.000' THEN
-- --           TRY_CONVERT (DECIMAL (18, 4), stow_item.quantity_completed)
-- --         ELSE
-- --           TRY_CONVERT (DECIMAL (18, 4), rate.rate)
-- --       END
-- --     ) AS stow_sell_sor_value,
/* ================================================================
    WCR Attributes For STOW EOM report
================================================================ */
    wcrstow.wo_subcon_tow_id AS wcrstow_wo_subcon_tow_id,
    wcrstow.subcon_rcti_no,
    subcon_rcti_id,
    wcr_status,
    wcrstow.wcr_udpate_dt,

--     wcrstow.rcti_amount,
--     wcrstow.total_rcti_amount,
    ISNULL(CAST (wcrstow.stow_completed_value AS DECIMAL (18, 2)), 0) AS wcr_stow_completed_value



--     stow_item.tow_status AS stow_item_tow_status
    -- WCR update date (source assumed dd/MM/yyyy → style 103),
    --     TRY_CONVERT (datetime, NULLIF(LTRIM(RTRIM(core.wcr_update_dt)), ''), 103) AS wcr_update_dt,
    --     CONVERT (
    --       VARCHAR (11),
    --       TRY_CONVERT (datetime, NULLIF(LTRIM(RTRIM(core.wcr_update_dt)), ''), 103),
    --       106
    --     ) AS wcr_update_dt_formatted,
  FROM
    stg.stg__vw_novus_stow AS stow
--     LEFT JOIN dbo.novus_stow_custom_field AS stow_custom_field ON stow.wo_subcon_tow_id = stow_custom_field.wo_subcon_tow_id
--     
--     AND stow_custom_field.field_name = 'COGC WORK ORDER NUMBER'
--     
--     LEFT JOIN dbo.novus_stow_custom_field AS stow_custom_field_voc ON stow.wo_subcon_tow_id = stow_custom_field_voc.wo_subcon_tow_id
--     AND stow_custom_field.field_name = 'VOC_Actual On-Site Date and Time'

/* ==============================================================================================
   BOQ comes from NOVUS Form for Paginated Report. BOQ comes from BOQ section for STOW EOM report
============================================================================================== */
    LEFT JOIN
    stg.stg__vw_novus_stow_item AS stow_item
    ON stow.wo_subcon_tow_id = stow_item.wo_subcon_tow_id
--     --Stow with following statuses were found in ODS but not Novus
--     --     AND stow_item.tow_status NOT IN ('CLAIM_DISPUTED', 'CLAIM_SUBMITTED')
--     -- AND stow.tow_status IN ('RCTI_GENERATED', 'RCTI_PROCESSED', 'WCR_Processed')
--     ---- Don't Use stow_item.sor_item_buy_id due to Null in stow_item;
--     --     LEFT JOIN dbo.novus_ods_rate_map AS rate_mapping ON stow_item.buy_item_code = rate_mapping.buy_item_id
--     LEFT JOIN dbo.novus_ods_rate_map AS rate_mapping ON form.sor = rate_mapping.buy_item_id
--     --   Use rate table to get sell/sor rate
--     LEFT JOIN dbo.novus_ods_rate AS rate ON rate_mapping.buy_item_id = rate.item_id
--     --     --rate.rate_type = 'buy' will return subcontractor price which can be retrieved from stow page.
--     AND rate.rate_type = 'sell'
--     AND stow.stow_create_dt >= rate.effective_from
--     AND (rate.effective_to IS NULL OR stow.stow_create_dt < DATEADD(DAY, 1, rate.effective_to))

/* ==============================================================================================
   WCR Section
============================================================================================== */
    RIGHT JOIN 
    stg.stg__vw_novus_wcr_stow_monthly AS wcrstow ON stow.gcis_stow_number = wcrstow.tow_reference_no
--     --task is for the task type used in WP16 Claims Report to clients (paginated report.)
--     --     LEFT JOIN dbo.novus_workorder_task AS wo_task ON core.work_order_id = wo_task.work_order_id
-- 
--     LEFT JOIN stg.novus_form AS form ON form.stow_id = stow.wo_subcon_tow_id
    
);
GO