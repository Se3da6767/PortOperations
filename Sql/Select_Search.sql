
USE [Port Operations];
GO

-- =========================================
-- 1. DISPLAY ALL VESSELS
-- =========================================
SELECT * FROM Vessels;


-- =========================================
-- 2. DISPLAY ALL CONTAINERS
-- =========================================
SELECT * FROM Containers;


-- =========================================
-- 3. DISPLAY ALL CREW MEMBERS
-- =========================================
SELECT * FROM CrewMembers;


-- =========================================
-- 4. DISPLAY ALL DEPENDENTS
-- =========================================
SELECT * FROM Dependents;


-- =========================================
-- 5. DISPLAY ALL PORT STAFF
-- =========================================
SELECT * FROM PortStaff;


-- =========================================
-- 6. DISPLAY ALL SUPPLIERS
-- =========================================
SELECT * FROM Suppliers;


-- =========================================
-- 7. DISPLAY ALL IMPORTERS
-- =========================================
SELECT * FROM Importers;


-- =========================================
-- 8. DISPLAY ALL PORT VEHICLES
-- =========================================
SELECT * FROM PortVehicles;


-- =========================================
-- 9. SEARCH VESSEL BY ID
-- =========================================
DECLARE @VesselID INT = 1;

SELECT *
FROM Vessels
WHERE vessel_ID = @VesselID;


-- =========================================
-- 10. SEARCH VESSEL BY NAME
-- =========================================
DECLARE @VesselName VARCHAR(100) = 'Pacific';

SELECT *
FROM Vessels
WHERE vessel_name LIKE '%' + @VesselName + '%';


-- =========================================
-- 11. SEARCH CONTAINER BY ID
-- =========================================
DECLARE @ContainerID INT = 101;

SELECT *
FROM Containers
WHERE container_ID = @ContainerID;


-- =========================================
-- 12. SEARCH CONTAINER BY CARGO TYPE
-- =========================================
DECLARE @CargoType VARCHAR(100) = 'Electronics';

SELECT *
FROM Containers
WHERE cargo_type LIKE '%' + @CargoType + '%';


-- =========================================
-- 13. SEARCH CREW MEMBER BY NAME
-- =========================================
DECLARE @CrewName VARCHAR(100) = 'Ahmed';

SELECT *
FROM CrewMembers
WHERE full_name LIKE '%' + @CrewName + '%';


-- =========================================
-- 14. SEARCH PORT STAFF BY NAME
-- =========================================
DECLARE @StaffName VARCHAR(100) = 'Sara';

SELECT *
FROM PortStaff
WHERE full_name LIKE '%' + @StaffName + '%';


-- =========================================
-- 15. SEARCH SUPPLIER BY NAME
-- =========================================
DECLARE @SupplierName VARCHAR(100) = 'Global';

SELECT *
FROM Suppliers
WHERE supplier_name LIKE '%' + @SupplierName + '%';


-- =========================================
-- 16. SEARCH IMPORTER BY NAME
-- =========================================
DECLARE @ImporterName VARCHAR(100) = 'Future';

SELECT *
FROM Importers
WHERE importer_name LIKE '%' + @ImporterName + '%';


-- =========================================
-- 17. SEARCH VEHICLE BY ID
-- =========================================
DECLARE @VehicleID INT = 1;

SELECT *
FROM PortVehicles
WHERE vehicle_ID = @VehicleID;
GO
