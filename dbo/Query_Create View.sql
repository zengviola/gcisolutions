SELECT

    s.name AS schema_name,

    v.name AS view_name,

    sm.definition AS view_sql

FROM sys.views v

JOIN sys.sql_modules sm 

    ON v.object_id = sm.object_id

JOIN sys.schemas s 

    ON v.schema_id = s.schema_id

WHERE v.name = 'dwh__vw_novus_stow'

ORDER BY s.name, v.name;