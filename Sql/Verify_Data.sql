USE [Port Operations];
-- Run after sample data, before adding or removing demo records.
SELECT TableName, ExpectedRows, ActualRows,
    CASE WHEN ExpectedRows = ActualRows THEN 'OK' ELSE 'CHECK' END AS RowCountStatus
FROM (
    SELECT 'Vessels' AS TableName, 4 AS ExpectedRows, COUNT(*) AS ActualRows FROM dbo.Vessels
    UNION ALL
    SELECT 'Suppliers' AS TableName, 4 AS ExpectedRows, COUNT(*) AS ActualRows FROM dbo.Suppliers
    UNION ALL
    SELECT 'Importers' AS TableName, 4 AS ExpectedRows, COUNT(*) AS ActualRows FROM dbo.Importers
    UNION ALL
    SELECT 'CrewMembers' AS TableName, 8 AS ExpectedRows, COUNT(*) AS ActualRows FROM dbo.CrewMembers
    UNION ALL
    SELECT 'PortStaff' AS TableName, 6 AS ExpectedRows, COUNT(*) AS ActualRows FROM dbo.PortStaff
    UNION ALL
    SELECT 'Containers' AS TableName, 12 AS ExpectedRows, COUNT(*) AS ActualRows FROM dbo.Containers
    UNION ALL
    SELECT 'Dependents' AS TableName, 6 AS ExpectedRows, COUNT(*) AS ActualRows FROM dbo.Dependents
    UNION ALL
    SELECT 'PortVehicles' AS TableName, 4 AS ExpectedRows, COUNT(*) AS ActualRows FROM dbo.PortVehicles
    UNION ALL
    SELECT 'Handles' AS TableName, 15 AS ExpectedRows, COUNT(*) AS ActualRows FROM dbo.Handles
    UNION ALL
    SELECT 'CrewMemberPhones' AS TableName, 9 AS ExpectedRows, COUNT(*) AS ActualRows FROM dbo.CrewMemberPhones
    UNION ALL
    SELECT 'SupplierPhones' AS TableName, 5 AS ExpectedRows, COUNT(*) AS ActualRows FROM dbo.SupplierPhones
    UNION ALL
    SELECT 'ImporterPhones' AS TableName, 5 AS ExpectedRows, COUNT(*) AS ActualRows FROM dbo.ImporterPhones
) AS Counts ORDER BY TableName;

-- All result sets below should be empty on the sample data.
DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS;
SELECT c.crew_ID FROM dbo.CrewMembers AS c WHERE NOT EXISTS (SELECT 1 FROM dbo.CrewMemberPhones AS p WHERE p.crew_ID = c.crew_ID);
SELECT v.vessel_ID FROM dbo.Vessels AS v
WHERE NOT EXISTS (SELECT 1 FROM dbo.CrewMembers AS c WHERE c.vessel_ID = v.vessel_ID)
   OR NOT EXISTS (SELECT 1 FROM dbo.Containers AS c WHERE c.vessel_ID = v.vessel_ID);
SELECT vehicle_ID FROM dbo.PortVehicles WHERE next_maintenance_date < last_maintenance_date;
