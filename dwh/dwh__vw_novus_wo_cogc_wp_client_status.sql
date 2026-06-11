
CREATE OR ALTER VIEW dwh.dwh__vw_novus_wo_cogc_wp_client_status 
AS 
(
  SELECT
    wo.novus_wo_id,
    wo.client_reference_no,
    wo.job_type,
    wo.gcis_work_order_number,
    wo.wo_link,
    wo.wo_link_dev,
    wo.wo_estimated_price_value,
    wo.wo_invoiced_value,
    wo.wo_create_dt,
    wo.labour_activity_type,
    wo.wo_appointment_start_date,
    wo.wo_appointment_end_date,
    wo.wo_address,
    wo.wo_description,
    wo.wo_status,
    wo_effective_date,
    wo_original_completion_date,
    wo_revised_revised_completion_date,
    wo_actual_completion_date,
    wo_update_dt,
    wo.work_order_update_by,
    wo_custom_field.wo_custom_field_value AS cogc_wo,
    wo_custom_field_wp.wo_custom_field_value AS WorkPackage,
--     wo_custom_field_sv.wo_custom_field_value AS supervisor,
    contact_person,
    client_status.client_status_no_num,
    client_status.client_status
    
  FROM
    dwh__vw_novus_wo_cogc AS wo
    LEFT JOIN novus_dim_client_status_stow_status_mapping AS client_status
        ON wo.stow_status = client_status.stow_status
--     LEFT JOIN stg.stg__vw_novus_workorder_custom_field AS wo_custom_field_sv ON wo.novus_wo_id = wo_custom_field_wp.novus_wo_id
--     AND wo_custom_field_sv.wo_custom_field_name = 'CoGC Site Supervisor'
);
GO