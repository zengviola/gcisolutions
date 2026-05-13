CREATE OR ALTER VIEW rpt__vw_novus_wp16_revenue_details AS (
  SELECT
    wo_link,
    wo_link_dev,
    wo.job_type,
    
    
    stow_link,
    stow_link_dev,
    -- keys
    wo.novus_wo_id,
    -- GCIS numbers
    wo.gcis_work_order_number,
    stow.gcis_stow_number,
    wo.cogc_wo,
    stow.stow_wo_subcon_tow_id,
    -- WO Columns
    wo.work_order_update_by,
    wo.wo_estimated_price_value,
    CAST (wo.wo_invoiced_value AS DECIMAL (18, 2)) AS wo_invoiced_value,
    -- STOW Columns
    stow.wo_status,
    stow.stow_status,
    stow.stow_buy_item_code,
    stow.stow_item_description,
    stow.stow_sell_sor_code,
    stow.labour_activity_type,
    labour.*,
    --------------------------------------------------------------
    -- Design BOQ
    --------------------------------------------------------------
    stow.buy_rate,
    planned_quantity,
    design_value,
    --------------------------------------------------------------
    -- Approved BOQ
    --------------------------------------------------------------
    approved_quantity,
    approved_value,
    --------------------------------------------------------------
    -- Completed BOQ
    --------------------------------------------------------------
    stow.completed_quantity,
    stow.completed_value,
    stow.stow_sell_sor_rate,
    stow.stow_sell_sor_value,
    --------------------------------------------------------------
    -- Dates (from work order + stow)
    --------------------------------------------------------------
    wo.wo_create_dt,
    CAST(wo.wo_create_dt AS date) AS WOCreateDate,
    stow.stow_create_dt,
--     stow.tow_status_old,
--     stow.tow_status_old_timestamp,
--     stow.tow_status_new,
--     stow.stow_status_update_dt,
--     stow.stow_status_change,
--     stow.status_difference_in_minutes,
    stow.stow_status_difference_in_days
--     wo.wo_status_old,
-- --     wo.wo_status_old_timestamp,
--     wo.wo_status_new,
-- --     wo.wo_audit_timestamp,
--     wo.wo_status_difference_in_minutes,
--     wo.wo_status_difference_in_days,
--     wo.wo_status_change,
--     stow_item_tow_status
  FROM
    dbo.dwh__vw_novus_workorder_details AS wo
    FULL OUTER JOIN dbo.dwh__vw_novus_stow_details AS stow ON wo.novus_wo_id = stow.novus_wo_id
--     LEFT JOIN dbo.novus_stow_item AS stow_item ON stow.stow_wo_subcon_tow_id = stow_item.wo_subcon_tow_id
    
    LEFT JOIN dwh__vw_novus_dim_labour_activity AS labour ON labour.LabourActivityCode = stow.labour_activity_type 
);
GO