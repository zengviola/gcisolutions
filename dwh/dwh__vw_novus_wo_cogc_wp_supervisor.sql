/* ================================================================
    Used by Internal Report - Work To Do Report
================================================================ */
CREATE OR ALTER VIEW dwh.dwh__vw_novus_wo_cogc_wp_supervisor
AS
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
    cogc_wo,
    WorkPackage,

    CASE
        WHEN wo_custom_field_sv.wo_custom_field_value = 'NA' THEN 'NA'
        ELSE ca.supervisor_formatted
    END AS supervisor,

    contact_person
FROM dwh.dwh__vw_novus_wo_cogc AS wo
LEFT JOIN stg.stg__vw_novus_workorder_custom_field AS wo_custom_field_sv
    ON wo.novus_wo_id = wo_custom_field_sv.novus_wo_id
   AND wo_custom_field_sv.wo_custom_field_name = 'CoGC Site Supervisor'
OUTER APPLY (
    SELECT STRING_AGG(
        UPPER(LEFT(value, 1)) + LOWER(SUBSTRING(value, 2, LEN(value))),
        ' '
    ) AS supervisor_formatted
    FROM STRING_SPLIT(wo_custom_field_sv.wo_custom_field_value, ' ')
) ca;
GO