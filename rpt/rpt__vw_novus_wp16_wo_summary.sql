/* ================================================================
    Used by Client Facing Report - Planned and Reactive Civil Work
================================================================ */

CREATE OR ALTER VIEW [rpt].[rpt__vw_novus_wp16_wo_summary]
AS
WITH joined AS (
    SELECT
        fact.novus_wo_id,
        TRY_CONVERT(int, client_status.client_status_no) AS client_status_no_num,  -- numeric for ordering
        client_status.client_status                      AS client_status_text
    FROM [dwh].[dwh__vw_novus_wo_stow] AS fact
    LEFT JOIN novus_dim_client_status_stow_status_mapping AS client_status
        ON fact.stow_status = client_status.stow_status
),
ranked AS (
    SELECT
        joined.novus_wo_id,
        joined.client_status_no_num,
        joined.client_status_text,
        ROW_NUMBER() OVER (
            PARTITION BY joined.novus_wo_id
            ORDER BY
                /* Emulate DAX MIN: push NULLs last, then smallest number first */
                CASE WHEN joined.client_status_no_num IS NULL THEN 1 ELSE 0 END,
                joined.client_status_no_num,
                /* Emulate FIRSTNONBLANK: prefer non-NULL status text */
                CASE WHEN joined.client_status_text IS NULL THEN 1 ELSE 0 END,
                joined.client_status_text
        ) AS row_number
    FROM joined 
)
SELECT
    fact.wo_link,
    fact.wo_link_dev,

    fact.stow_link,
    fact.stow_link_dev,
    fact.cogc_wo,
    fact.gcis_work_order_number,
    fact.gcis_stow_number,
    fact.wo_status,
    fact.wo_appointment_start_date,
    fact.wo_appointment_end_date,
    fact.stow_status,
    fact.buy_item_code_description,
    fact.boq_item_planned,
    fact.planned_quantity,
    fact.stow_appointment_start_date,
    fact.stow_appointment_end_date,
    fact.labour_activity_type,

    fact.work_order_update_by,
    fact.wo_create_dt,
--     fact.wo_create_by,
    fact.novus_wo_id,
    /* ================================================================
    Form Attributes
    ================================================================ */
--     fact.contractor_name,
--     fact.form_name,
--     fact.form_create_time,
--     fact.form_create_time_formatted,
--     fact.form_link,
    fact.stow_wo_subcon_tow_id,
    fact.WorkPackage,
    fact.supervisor,
    fact.voc_actual_onsite_dt,
    stow_create_dt_qld,

    client_status.client_status,
    client_status.client_status_no,
    ranked.client_status_text    AS client_status_wo_level,
    ranked.client_status_no_num  AS client_status_no_wo_level,
    labour_activity.LabourActivityDescription,
    labour_activity.WorkPackageCode,
    labour_activity.WorkPackageCategory

-- Grain: one row per WO × STOW. A single WO can have multiple STOWs (e.g. multiple BOQ items),
-- so multiple rows per novus_wo_id are expected and intentional.
FROM [dwh].[dwh__vw_novus_wo_stow] AS fact
LEFT JOIN dwh__vw_novus_dim_labour_activity AS labour_activity ON fact.labour_activity_type = labour_activity.LabourActivityCode
LEFT JOIN novus_dim_client_status_stow_status_mapping AS client_status
    ON fact.stow_status = client_status.stow_status
LEFT JOIN ranked 
    ON ranked.novus_wo_id = fact.novus_wo_id
   AND ranked.row_number = 1;