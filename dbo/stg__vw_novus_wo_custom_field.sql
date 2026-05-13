CREATE OR ALTER VIEW stg.stg__vw_novus_workorder_custom_field
AS
SELECT
    work_order_id AS novus_wo_id,
    field_name    AS wo_custom_field_name,
    value_text    AS wo_custom_field_value
FROM dbo.novus_workorder_custom_field
WHERE field_name = 'COGC WORK ORDER NUMBER'
OR field_name = 'Work Package'
OR field_name = 'CoGC Site Supervisor'
GO