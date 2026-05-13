CREATE
OR ALTER VIEW stg.novus_workorder AS SELECT
  work_order_id AS novus_wo_id,
  sap_work_order_no,
  wo_address,
  wo_description,
  status_name AS wo_status,
  ep_d_value,
  invoice_d_value,
  TRY_CONVERT (datetime, NULLIF(LTRIM(RTRIM(create_dt)), '')) AS wo_create_dt
FROM
  dbo.novus_workorder;
GO