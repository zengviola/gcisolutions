SELECT gcis_stow_number, COUNT(*) AS cnt
FROM [stg].[stg__vw_novus_stow]
GROUP BY gcis_stow_number
HAVING COUNT(*) > 1; 