CREATE OR ALTER VIEW rpt.rpt__vw_novus_finance_eom_wp17
AS
SELECT
    wo.client_reference_no,
    wo.wo_link,
    wo.WorkPackage,
    parent_work_order_type AS work_order_type,
    stow.gcis_work_order_number,
    stow.novus_wo_id,
    stow.stow_create_dt_qld,
    stow.wo_status,
    stow_status,
    CASE
        WHEN stow_status = 'Draft'     THEN 1
        WHEN stow_status = 'Accepted'  THEN 2
        WHEN issue_to_eom.Days <= 9000   THEN 3
        WHEN issue_to_eom.Days <= 12000 THEN 4
        WHEN issue_to_eom.Days <= 18000  THEN 5
        ELSE 6
    END AS stow_status_no,
    stow.region_name,
    stow.gcis_stow_number,
    stow.stow_link,
    contractor_name,
    supervisor,
    stow_address,
    stow_latitude,
    stow_longitude,
    stow_start_date,
    stow_appointment_end_date,
    stow.stow_issued_on,
    stow.stow_issued_by,
    stow.stow_invoiced_value,
    stow.stow_due_date,
    stow.stow_eta,
    stow.stow_etr,
    wo.job_type,
    stow.job_type AS stow_job_type,
    buy_item_code_description,
    approved_value,
    completed_buy_value,
    subcon_rcti_id,
    subcon_rcti_no,
    wcrstow_wo_subcon_tow_id,
    wcr_stow_completed_value,
    wcr_status,

    /* Issued to EOM Bucket */
    CASE
        WHEN stow.stow_issued_on IS NULL THEN NULL
        WHEN issue_to_eom.Days <= 30  THEN '0-30 days'
        WHEN issue_to_eom.Days <= 60  THEN '31-60 days'
        WHEN issue_to_eom.Days <= 90  THEN '61-90 days'
        WHEN issue_to_eom.Days <= 120 THEN '91-120 days'
        WHEN issue_to_eom.Days <= 180 THEN '121+days'
        ELSE '180+days'
    END AS Issued_to_EOM_Bucket,
    
    CASE
        WHEN issue_to_eom.Days <= 30  THEN 1
        WHEN issue_to_eom.Days <= 60  THEN 2
        WHEN issue_to_eom.Days <= 90  THEN 3
        WHEN issue_to_eom.Days <= 120 THEN 4
        WHEN issue_to_eom.Days <= 180 THEN 5
        ELSE 6
    END AS Issued_to_EOM_Bucket_No,
    
    CASE
        WHEN wcr_status IS NULL
             OR wcr_status = ''
        THEN 'Approved for payment'
        ELSE wcr_status
    END AS WCR_Status_Final,

    'Last Reload (Prod): '
        + FORMAT(
            CAST(
                SYSDATETIMEOFFSET() AT TIME ZONE 'E. Australia Standard Time'
                AS DATETIME
            ),
            'dd-MMM-yyyy hh:mm tt',
            'en-AU'
        ) AS LastReload
FROM dwh.dwh__vw_novus_wo_cogc AS wo
INNER JOIN dwh.dwh__vw_novus_stow_with_items_and_wcr AS stow
    ON wo.novus_wo_id = stow.novus_wo_id

    /* Issued to EOM Bucket */
CROSS APPLY (
    SELECT
        DATEDIFF(
            DAY,
            CAST(stow.stow_issued_on AS DATE),
            EOMONTH(GETDATE())
        ) AS Days
) issue_to_eom;
GO