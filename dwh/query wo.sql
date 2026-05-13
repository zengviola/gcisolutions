-- SELECT COUNT(*) FROM dwh.dwh__vw_novus_wo_cogc
-- SELECT DISTINCT * FROM novus_workorder_custom_field 
-- WHERE businesskey_01 = 3329437
-- SELECT DISTINCT * FROM stg.stg__vw_novus_workorder_custom_field
-- WHERE 
-- novus_wo_id = 3329437
-- AND 
-- wo_custom_field_name = 'CoGC Site Supervisor'
-- SELECT DISTINCT * FROM dwh.dwh__vw_novus_wo_cogc 


-- SELECT DISTINCT * FROM dwh.dwh__vw_novus_wo_cogc_wp_supervisor 
-- WHERE novus_wo_id = 3329437

-- SELECT COUNT(*) 
-- -- FROM dwh__vw_novus_wo_cogc_wp_supervisor
-- SELECT *
-- FROM dwh.dwh__vw_novus_wo_cogc AS wo
--     LEFT JOIN stg.stg__vw_novus_workorder_custom_field AS wo_custom_field_sv ON wo.novus_wo_id = wo_custom_field_sv.novus_wo_id
--     AND wo_custom_field_sv.wo_custom_field_name = 'CoGC Site Supervisor'
--     WHERE wo.novus_wo_id = 3329437

-- SELECT COUNT(*) FROM rpt__vw_novus_claim_report

-- 1.
SELECT * FROM rpt.rpt__vw_novus_claim_report
WHERE cogc_wo = '21000330'

-- 2
-- SELECT * FROM dwh.dwh__vw_novus_wp16_wo_summary
-- WHERE cogc_wo = '21000330'

-- 3.
-- SELECT * 
--   FROM
--     dwh.dwh__vw_novus_wo_cogc_wp_supervisor AS wo
--     INNER JOIN stg__vw_novus_stow AS stow ON wo.novus_wo_id = stow.novus_wo_id
-- -- FROM dwh__vw_novus_wp16_wo_summary
-- WHERE cogc_wo = '21000330'

SELECT * FROM stg__vw_novus_stow 
WHERE gcis_stow_number = 'SSR004560-1'

-- SELECT * 
--   FROM dwh__vw_novus_stow
-- WHERE cogc_wo = '21000330'
-- 3.
-- SELECT * FROM dwh.dwh__vw_novus_wo_cogc_wp_supervisor 
-- WHERE cogc_wo = '21000330'
-- 4.
-- SELECT * FROM dwh.dwh__vw_novus_wo_cogc AS wo
--     LEFT JOIN stg.stg__vw_novus_workorder_custom_field AS wo_custom_field_sv ON wo.novus_wo_id = wo_custom_field_sv.novus_wo_id
--     AND wo_custom_field_sv.wo_custom_field_name = 'CoGC Site Supervisor'
-- WHERE cogc_wo = '21000330'
