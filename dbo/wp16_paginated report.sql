CREATE OR ALTER  VIEW rpt.[rpt__vw_novus_paginated_claim_report]
AS
(
  SELECT DISTINCT

/* ================================================================
   Work Order Attributes
   ================================================================ */

    wo.WorkPackage,  
    wo.wo_link,
    wo.wo_link_dev,
    wo.work_order_update_by,
    wo.cogc_wo,
    wo.gcis_work_order_number,
    wo.wo_create_dt,
    wo.wo_appointment_start_date,
    wo.wo_appointment_end_date,
    wo.client_reference_no,
    wo.job_type,

/* ================================================================
   STOW Attributes
   ================================================================ */
    stow.wo_subcon_tow_id,
    stow.novus_wo_id,
    stow.region_name,
    stow.stow_create_dt,

    stow.wo_status,
    stow.stow_status,
    stow.stow_link,
    stow.stow_link_dev,
    stow.stow_appointment_start_date,
    stow.stow_appointment_end_date,
    stow.contractor_name,
    stow.stow_wo_subcon_tow_id,
/* ================================================================
   STOW Form Attributes
================================================================ */
    stow.form_id,
    stow.sor,
    stow.item_description,
    stow.has_signature,
    stow.quantity,
    stow.rate_map_match_status,
    stow.sor_total,
    wcrstow.subcon_rcti_no,
    wcrstow.stow_amount,
    wcrstow.rcti_amount,
    wcrstow.total_rcti_amount,
    -- stow.tow_reference_no IS NOT COGC Work Order Number
    stow.cogc_work_order_number,
    -- legacy columns
    'No longer Needed' AS claimed_period,
    'No longer Needed' AS go_form_columns,
--     wo_task.category_name AS wo_task_category_name,
    wo.wo_address AS job_address,
    wo.wo_description AS job_description,
   /* ================================================================
   BOQ Section
   ================================================================ */
--     stow.stow_buy_item_code,
    stow.stow_sell_sor_code,
--     stow.stow_item_description,
--     stow.completed_quantity AS buy_quantity,
--     stow.buy_item_code_description,
--     stow.stow_sell_sor_rate AS sor_rate,
    'No Need' AS sor_item,
    'Not in ODS' AS item_type,

    --	rate.rate AS sor_rate,
    --	TRY_CONVERT(DECIMAL(18,4), stow_item.quantity_completed)
    --      * TRY_CONVERT(DECIMAL(18,4), rate.rate) AS sor_total,

    

--     stow.stow_sell_sor_value AS sor_total,

--     forminstanceId AS form_id,
    --core.subcon_rcti_no,

    --stow_item.tow_reference_no,
    -- urgent/not urgent
    wo.labour_activity_type AS stow_job_type,
    -- WCR update date (source assumed dd/MM/yyyy → style 103),
    TRY_CONVERT (datetime, NULLIF(LTRIM(RTRIM(wcrstow.wcr_update_dt)), ''), 103) AS wcr_update_dt,
    CONVERT (
      VARCHAR (11),
      TRY_CONVERT (datetime, NULLIF(LTRIM(RTRIM(wcrstow.wcr_update_dt)), ''), 103),
      106
    ) AS wcr_update_dt_formatted
    --CONVERT (VARCHAR (20), TRY_CONVERT (datetime, NULLIF(LTRIM(RTRIM(core.create_dt)), '')), 113) AS wo_create_dt_formatted


  FROM
    dwh__vw_novus_wo_cogc AS wo
   /* ================================================================
   STOW Version 
   - Not stg.stg__vw_novus_stow - doesn't have cogc
   ================================================================ */
    FULL OUTER JOIN dwh.dwh__vw_novus_stow_with_form_item AS stow ON wo.novus_wo_id = stow.novus_wo_id
    FULL OUTER JOIN dbo.novus_wcr_stow AS wcrstow ON stow.wo_subcon_tow_id = wcrstow.wo_subcon_tow_id

--     LEFT JOIN novus_form_header AS form_header ON form_header.form_Instance_Id = stow.wo_subcon_tow_id
--     LEFT JOIN dbo.novus_workorder_task AS wo_task ON wo.novus_wo_id = wo_task.work_order_id
    --LEFT JOIN dbo.novus_workorder_item AS wo_item
    --    ON core.work_order_id = wo_item.work_order_id
    WHERE 
--     stow_status NOT IN ('Accepted', 'Issued - Not Yet Accpeted','Draft')
--     AND completed_quantity <> 0
--     AND 
    wo.client_reference_no IN ('CFR_CM_CASE2', 'CFR_test_RM')
--     AND forminstanceId ='2390900'
);

GO