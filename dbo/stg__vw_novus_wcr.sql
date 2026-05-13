CREATE OR ALTER VIEW stg.stg__vw_novus_wcr_stow 
AS 
(
  SELECT
    wo_subcon_tow_id,
    subcon_rcti_no,
    subcon_rcti_id,
    tow_reference_no,
    status AS wcr_status,
    ISNULL(stow_amount, 0) AS stow_completed_value,
    ISNULL(CAST (rcti_amount AS DECIMAL (18, 2)), 0) AS rcti_amount,
    ISNULL(total_rcti_amount, 0) AS total_rcti_amount,
--     TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(wcr_create_dt)), ''), 103) AS wcr_create_dt,
    TRY_CONVERT (DATE, NULLIF(LTRIM(RTRIM(wcr_update_dt)), ''), 103) AS wcr_udpate_date,
    TRY_CONVERT (datetime2, NULLIF(LTRIM(RTRIM(wcr_update_dt)), ''), 103) AS wcr_udpate_dt

  FROM
    dbo.novus_wcr_stow
)
GO