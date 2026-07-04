-- Runs once via the mssql-init service after mssql reports healthy.
-- Creates the application database and a read-only login for Grafana.
-- $(GRAFANA_DB_PASSWORD) is an sqlcmd scripting variable, passed in with `-v`.

IF DB_ID(N'dazzled') IS NULL
BEGIN
    CREATE DATABASE dazzled;
END
GO

USE dazzled;
GO

IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = N'grafana_readonly')
BEGIN
    CREATE LOGIN grafana_readonly WITH PASSWORD = N'$(GRAFANA_DB_PASSWORD)';
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'grafana_readonly')
BEGIN
    CREATE USER grafana_readonly FOR LOGIN grafana_readonly;
END
GO

GRANT SELECT ON SCHEMA::dbo TO grafana_readonly;
GO
