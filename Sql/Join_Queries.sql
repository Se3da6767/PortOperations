-- Containers by Vessel
SELECT
    V.vessel_ID,
    V.vessel_name,
    V.operational_status,
    C.container_ID,
    C.cargo_type,
    C.container_weight
FROM Vessels AS V
INNER JOIN Containers AS C
    ON V.vessel_ID = C.vessel_ID;
GO
-- Container Parties
SELECT
    C.container_ID,
    C.cargo_type,
    C.customs_fee,
    S.supplier_ID,
    S.supplier_name,
    I.importer_ID,
    I.importer_name
FROM Containers AS C
INNER JOIN Suppliers AS S
    ON C.supplier_ID = S.supplier_ID
INNER JOIN Importers AS I
    ON C.importer_ID = I.importer_ID;
GO
-- Vessel Crew
SELECT
    V.vessel_ID,
    V.vessel_name,
    CM.crew_ID,
    CM.full_name,
    CM.role,
    CM.salary
FROM Vessels AS V
INNER JOIN CrewMembers AS CM
    ON V.vessel_ID = CM.vessel_ID;
GO
-- Handling Activity
SELECT
    PS.staff_ID,
    PS.full_name,
    C.container_ID,
    C.cargo_type,
    H.handling_date,
    H.handling_status
FROM Handles AS H
INNER JOIN PortStaff AS PS
    ON H.staff_ID = PS.staff_ID
INNER JOIN Containers AS C
    ON H.container_ID = C.container_ID;
GO
-- Vehicle Assignments
SELECT
    PS.staff_ID,
    PS.full_name,
    PS.role,
    PV.vehicle_ID,
    PV.vehicle_type,
    PV.last_maintenance_date,
    PV.next_maintenance_date
FROM PortVehicles AS PV
INNER JOIN PortStaff AS PS
    ON PV.driver_staff_ID = PS.staff_ID;
GO
