/* ================================================================
    Used by ALDS-WP16-Projects
================================================================ */
CREATE OR ALTER VIEW rpt.[rpt__vw_novus_claims_submitted_report]
AS
(
  SELECT 
--   stow_address, 
--   stow_link,
--   gcis_stow_number,
--   novus_wo_id,
--   wo_subcon_tow_id,
--   wo_name
    CustomerBillingRef AS cogc_work_order,
    "Order" AS gcis_work_order_number,
    OrdHdr4 AS asset_id,
    Street AS address,
    WorkOrderDescription AS cogc_scope,
    Activity AS status,
    CreatedOn AS received_date,
    OpSystemStatus AS status2，
    ClientPlanningField AS Client
  FROM sap_workorder_export);
--   FROM stg.stg__vw_novus_stow);
GO