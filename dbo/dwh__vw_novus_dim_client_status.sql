/* ================================================================
    Used by Client Facing Report - Planned and Reactive Civil Work
================================================================ */
CREATE OR ALTER VIEW dwh.dwh__vw_novus_dim_client_status
AS
SELECT DISTINCT client_status, client_status_no
FROM novus_dim_client_status_stow_status_mapping
GO