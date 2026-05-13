CREATE OR ALTER VIEW stg.stg__vw_novus_wcr_stow_monthly
AS
SELECT
    wo_subcon_tow_id,
    subcon_rcti_no,
    subcon_rcti_id,
    tow_reference_no,
    wcr_status,
    stow_completed_value,
    rcti_amount,
    total_rcti_amount,
--     TRY_CONVERT(datetime2, NULLIF(LTRIM(RTRIM(wcr_create_dt)), ''), 103) AS wcr_create_dt,
    wcr_udpate_date,
    wcr_udpate_dt
FROM stg.stg__vw_novus_wcr_stow
WHERE
    TRY_CONVERT(date, wcr_udpate_date, 103)
        >= DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1)
    AND
    TRY_CONVERT(date, wcr_udpate_date, 103)
        < DATEADD(MONTH, 1, DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1));
GO