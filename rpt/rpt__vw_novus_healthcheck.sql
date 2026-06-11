/* ================================================================
    Used by Internal Report - HealthCheck Report
================================================================ */
CREATE OR ALTER VIEW rpt.rpt__vw_novus_healthcheck AS SELECT
  wo_lifecycle.*,
  
  CASE
    WHEN LOWER(wo_lifecycle.stow_status) = 'accepted'
      THEN 'Accepted - Not Yet Onsite'
    ELSE wo_lifecycle.stow_status
  END AS stow_status_display,

  healthcheck_status.slicer_healthcheck_status,
  mins.minutes_since_update_qld,
  
/* ================= Age Since Status Updated ================= */
  CASE
    WHEN mins.minutes_since_update_qld IS NULL THEN NULL

    WHEN mins.minutes_since_update_qld < 60 THEN
      CAST(mins.minutes_since_update_qld AS varchar(10)) + 'm'

    WHEN mins.minutes_since_update_qld < 1440 THEN
      CAST(mins.minutes_since_update_qld / 60 AS varchar(10)) + 'h '
      + RIGHT(
          '00' + CAST(mins.minutes_since_update_qld % 60 AS varchar(2)),
          2
        ) + 'm'

    ELSE
      CAST(mins.minutes_since_update_qld / 1440 AS varchar(10)) + 'd '
      + CAST((mins.minutes_since_update_qld % 1440) / 60 AS varchar(10)) + 'h'
  END AS [Since Status Updated],
  /* ============================================================ */

  labour.*
  ,
  'Last Reload (Prod): ' + FORMAT (CAST (SYSDATETIMEOFFSET () AT TIME ZONE 'E. Australia Standard Time' AS DATETIME), 'dd-MMM-yyyy hh:mm tt', 'en-AU') AS LastReload,
  CASE
    WHEN wo_lifecycle.stow_create_dt_qld IS NULL THEN
      NULL /* WCR in Subcontractor Submit */
    WHEN LOWER(wo_lifecycle.stow_status) = 'wcr in subcontractor submit'
      AND mins.minutes_since_update_qld >= 60 * 24 * 1 THEN
      900
    WHEN LOWER(wo_lifecycle.stow_status) = 'wcr in subcontractor submit'
      AND mins.minutes_since_update_qld < 60 * 24 * 1 THEN
      1900
      /* WCR generated */
    WHEN LOWER(wo_lifecycle.stow_status) = 'wcr in generated'
      AND mins.minutes_since_update_qld >= 60 * 24 * 1 THEN
      800
    WHEN LOWER(wo_lifecycle.stow_status) = 'wcr in generated'
      AND mins.minutes_since_update_qld < 60 * 24 * 1 THEN
      1800
      /* WCR draft */
    WHEN LOWER(wo_lifecycle.stow_status) = 'wcr in draft'
      AND mins.minutes_since_update_qld >= 60 * 24 * 1 THEN
      700
    WHEN LOWER(wo_lifecycle.stow_status) = 'wcr in draft'
      AND mins.minutes_since_update_qld < 60 * 24 * 1 THEN
      1700
      /* Claim Submitted */
    WHEN LOWER(wo_lifecycle.stow_status) = 'claim submitted'
      AND mins.minutes_since_update_qld >= 60 * 24 * 3 THEN
      600
    WHEN LOWER(wo_lifecycle.stow_status) = 'claim submitted'
      AND mins.minutes_since_update_qld < 60 * 24 * 3 THEN
      1600
      /* Work Complete */
    WHEN LOWER(wo_lifecycle.stow_status) = 'work complete'
      AND mins.minutes_since_update_qld >= 60 * 24 * 3 THEN
      500
    WHEN LOWER(wo_lifecycle.stow_status) = 'work complete'
      AND mins.minutes_since_update_qld < 60 * 24 * 3 THEN
      1500
      /* Onsite */
    WHEN LOWER(wo_lifecycle.stow_status) = 'onsite'
      AND mins.minutes_since_update_qld > 60 THEN
      400
    WHEN LOWER(wo_lifecycle.stow_status) = 'onsite' THEN
      1400
      /* Accepted */
    WHEN LOWER(wo_lifecycle.stow_status) = 'accepted'
      AND mins.minutes_since_update_qld > 60 THEN
      300
    WHEN LOWER(wo_lifecycle.stow_status) = 'accepted'
      AND mins.minutes_since_update_qld <= 60 THEN
      1300
      /* Issued - Not Yet Accepted */
    WHEN LOWER(wo_lifecycle.stow_status) = 'issued - not yet accepted'
      AND mins.minutes_since_update_qld > 60 THEN
      200
    WHEN LOWER(wo_lifecycle.stow_status) = 'issued - not yet accepted' THEN
      1200
      /* Draft */
    WHEN LOWER(wo_lifecycle.stow_status) = 'draft'
      AND mins.minutes_since_update_qld >= 60 THEN
      100
    WHEN LOWER(wo_lifecycle.stow_status) = 'draft'
      AND mins.minutes_since_update_qld < 60 THEN
      1100
      /* Default */
    ELSE
      1000
  END AS healthcheck_status_no
FROM
  dwh__vw_novus_healthcheck AS wo_lifecycle
  LEFT JOIN dwh__vw_novus_dim_labour_activity AS labour ON labour.LabourActivityCode = wo_lifecycle.labour_activity_type 
  LEFT JOIN dbo.novus_dim_healthcheck_status AS healthcheck_status ON wo_lifecycle.stow_status = healthcheck_status.stow_status 
  CROSS APPLY (
    SELECT
      DATEDIFF(MINUTE, CAST (wo_lifecycle.stow_update_dt_qld AS datetime2), CAST (SYSDATETIMEOFFSET () AT TIME ZONE 'E. Australia Standard Time' AS datetime2)) AS minutes_since_update_qld
      
  ) AS mins
;
GO