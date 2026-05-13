-- A. Does the table exist with this schema?
SELECT s.name AS SchemaName, t.name AS TableName
FROM sys.tables t
JOIN sys.schemas s ON s.schema_id = t.schema_id
WHERE t.name = N'novus_wp17_feedback';

-- If nothing returns, you have the wrong name or wrong database.

-- B. Confirm the exact fully qualified name that the connector must use:
SELECT QUOTENAME(s.name) + N'.' + QUOTENAME(t.name) AS FullyQualifiedName
FROM sys.tables t
JOIN sys.schemas s ON s.schema_id = t.schema_id
WHERE t.name = N'novus_wp17_feedback';

-- C. Check your identity’s visibility (replace principal):
-- If using Azure AD:
-- CREATE USER [Your-AAD-User-or-App] FROM EXTERNAL PROVIDER;
-- Then grant at least SELECT (to read metadata) and INSERT (to write):
GRANT SELECT ON OBJECT::dbo.novus_wp17_feedback TO [viola.zeng@gcisolutions.com.au];
GRANT INSERT ON OBJECT::dbo.novus_wp17_feedback TO [viola.zeng@gcisolutions.com.au];