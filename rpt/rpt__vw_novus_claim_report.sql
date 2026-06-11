CREATE OR ALTER VIEW rpt.rpt__vw_novus_claim_report
AS
WITH joined AS (
    SELECT
        fact.novus_wo_id,
        TRY_CONVERT(int, map.client_status_no) AS client_status_no_num,
        map.client_status                     AS client_status_text
    FROM dwh.dwh__vw_novus_wp16_wo_summary AS fact
--     LEFT JOIN novus_dim_client_status_stow_status_mapping AS map
--         ON fact.stow_status = map.stow_status
),
ranked AS (
    SELECT
        j.novus_wo_id,
        j.client_status_no_num,
        j.client_status_text,
        ROW_NUMBER() OVER (
            PARTITION BY j.novus_wo_id
            ORDER BY
                -- DAX MIN(): smallest non-null number
                CASE WHEN j.client_status_no_num IS NULL THEN 1 ELSE 0 END,
                j.client_status_no_num,
                -- DAX FIRSTNONBLANK(): prefer non-null text
                CASE WHEN j.client_status_text IS NULL THEN 1 ELSE 0 END,
                j.client_status_text
        ) AS rn
    FROM joined j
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

    fact.stow_appointment_start_date,
    fact.stow_appointment_end_date,
    fact.labour_activity_type,
    fact.form_name,
    fact.form_create_time,
    fact.form_create_time_formatted,
    fact.form_link,
    fact.work_order_update_by,
    fact.wo_create_dt,
    fact.novus_wo_id,
    fact.contractor_name,

    fact.WorkPackage,
    fact.supervisor,
    /* ================================================================
    Form Attributes
    ================================================================ */
    contact_person,
    /* ================================================================
    STOW Attributes
    ================================================================ */
--     fact.voc_actual_onsite_dt,
--     fact.buy_item_code_description,
--     fact.boq_item_planned,
--     fact.planned_quantity,
--     fact.stow_wo_subcon_tow_id,
    fact.stow_create_dt_qld,

    map.client_status,
    map.client_status_no,

    r.client_status_text   AS client_status_wo_level,
    r.client_status_no_num AS client_status_no_wo_level,

    la.LabourActivityDescription,
    la.WorkPackageCode,
    la.WorkPackageCategory
FROM dwh.dwh__vw_novus_wp16_wo_summary AS fact
LEFT JOIN dwh__vw_novus_dim_labour_activity AS la
    ON fact.labour_activity_type = la.LabourActivityCode
LEFT JOIN novus_dim_client_status_stow_status_mapping AS map
    ON fact.stow_status = map.stow_status
LEFT JOIN ranked r
    ON r.novus_wo_id = fact.novus_wo_id
   AND r.rn = 1;
GO
