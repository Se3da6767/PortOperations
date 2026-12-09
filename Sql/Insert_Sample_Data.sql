USE [Port Operations];
GO
SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;

-- =====================================
-- 1. VESSELS
-- =====================================
INSERT INTO Vessels
(vessel_ID, vessel_name, operational_status,
 scheduled_maintenance_date, max_cargo_capacity,
 departure_date_time, departure_port, arrival_destination)
VALUES
(1, 'Pacific Voyager', 'Active', '2027-02-15', 45000,
 '2026-12-05 08:30:00', 'Alexandria', 'Singapore'),

(2, 'Atlantic Pioneer', 'Docked', '2027-03-10', 38000,
 '2026-12-08 10:00:00', 'Port Said', 'Rotterdam'),

(3, 'Ocean Star', 'Under Maintenance', '2026-12-20', 52000,
 '2026-12-15 14:00:00', 'Damietta', 'Jeddah'),

(4, 'Sea Explorer', 'Active', '2027-01-25', 30000,
 '2026-12-12 09:00:00', 'Alexandria', 'Dubai');


-- =====================================
-- 2. SUPPLIERS
-- =====================================
INSERT INTO Suppliers
(supplier_ID, supplier_name, contact_information,
 street, city, country)
VALUES
(1, 'Global Marine Supplies', 'info@globalmarine.com',
 'Harbor Street', 'Alexandria', 'Egypt'),

(2, 'Oceanic Trading', 'contact@oceanic.com',
 'Main Road', 'Cairo', 'Egypt'),

(3, 'Blue Wave Logistics', 'sales@bluewave.com',
 'Port Avenue', 'Rotterdam', 'Netherlands'),

(4, 'Sea Cargo Solutions', 'support@seacargo.com',
 'Marine Street', 'Dubai', 'UAE');


-- =====================================
-- 3. IMPORTERS
-- =====================================
INSERT INTO Importers
(importer_ID, importer_name, contact_information,
 street, city, country)
VALUES
(1, 'Future Electronics', 'info@futureelectronics.com',
 'Technology Street', 'Cairo', 'Egypt'),

(2, 'Global Food Company', 'sales@globalfood.com',
 'Market Street', 'Alexandria', 'Egypt'),

(3, 'Modern Industries', 'contact@modernindustries.com',
 'Industrial Road', 'Dubai', 'UAE'),

(4, 'Euro Trade Group', 'info@eurotrade.com',
 'Business Avenue', 'Rotterdam', 'Netherlands');


-- =====================================
-- 4. CREW MEMBERS
-- =====================================
INSERT INTO CrewMembers
(crew_ID, full_name, role, salary, birth_date,
 additional_details, vessel_ID)
VALUES
(1, 'Ahmed Hassan', 'Captain', 8500, '1980-05-12',
 'Senior vessel captain', 1),

(2, 'Omar Ali', 'Engineer', 6200, '1988-09-20',
 'Marine engine engineer', 1),

(3, 'John Smith', 'Navigator', 5800, '1985-03-15',
 'Navigation specialist', 2),

(4, 'Mohamed Samir', 'Mechanic', 4900, '1990-11-08',
 'Maintenance crew member', 2),

(5, 'Ali Mahmoud', 'Captain', 9000, '1978-07-22',
 'Experienced captain', 3),

(6, 'David Brown', 'Engineer', 6500, '1987-01-17',
 'Engine department', 3),

(7, 'Youssef Adel', 'Navigator', 5600, '1992-06-30',
 'Navigation department', 4),

(8, 'Michael Wilson', 'Mechanic', 5000, '1989-12-05',
 'Technical crew member', 4);


-- =====================================
-- 5. PORT STAFF
-- =====================================
-- Insert supervisors first
INSERT INTO PortStaff
(staff_ID, full_name, role, salary,
 additional_details, supervisor_staff_ID)
VALUES
(1, 'Sara Mohamed', 'Port Manager', 9000,
 'Main port manager', NULL),

(2, 'Khaled Ibrahim', 'Operations Supervisor', 7000,
 'Operations department supervisor', NULL),

(3, 'Mona Ahmed', 'Cargo Handler', 4500,
 'Container handling department', 2),

(4, 'Ali Mostafa', 'Vehicle Driver', 4000,
 'Port vehicle driver', 2),

(5, 'Hassan Tarek', 'Inspector', 4800,
 'Container inspection', 1),

(6, 'Nour Adel', 'Cargo Handler', 4300,
 'Cargo handling staff', 2);


-- =====================================
-- 6. CONTAINERS
-- =====================================
INSERT INTO Containers
(container_ID, container_weight, cargo_type, customs_fee,
 vessel_ID, supplier_ID, importer_ID)
VALUES
(101, 12000, 'Electronics', 850, 1, 1, 1),
(102, 15000, 'Food', 600, 1, 2, 2),
(103, 18000, 'Machinery', 950, 1, 3, 3),

(104, 9000, 'Textiles', 400, 2, 2, 4),
(105, 11000, 'Electronics', 700, 2, 1, 1),
(106, 20000, 'Furniture', 800, 2, 4, 2),

(107, 17000, 'Machinery', 1000, 3, 3, 3),
(108, 13000, 'Food', 550, 3, 2, 2),
(109, 8000, 'Textiles', 350, 3, 4, 4),

(110, 14000, 'Electronics', 750, 4, 1, 1),
(111, 16000, 'Furniture', 650, 4, 4, 3),
(112, 10000, 'Food', 500, 4, 2, 2);


-- =====================================
-- 7. DEPENDENTS
-- =====================================
INSERT INTO Dependents
(crew_ID, dependent_name, gender, birth_date)
VALUES
(1, 'Mariam Hassan', 'Female', '2010-04-15'),
(1, 'Adam Hassan', 'Male', '2014-08-20'),
(2, 'Laila Ali', 'Female', '2016-02-11'),
(3, 'Daniel Smith', 'Male', '2012-09-05'),
(5, 'Yasmin Mahmoud', 'Female', '2011-12-18'),
(7, 'Salma Adel', 'Female', '2018-03-25');


-- =====================================
-- 8. PORT VEHICLES
-- =====================================
INSERT INTO PortVehicles
(vehicle_ID, vehicle_type, last_maintenance_date,
 next_maintenance_date, driver_staff_ID)
VALUES
(1, 'Forklift', '2026-10-01', '2027-01-01', 4),
(2, 'Terminal Tractor', '2026-09-15', '2026-12-15', 4),
(3, 'Cargo Truck', '2026-11-01', '2027-02-01', 3),
(4, 'Crane', '2026-08-20', '2027-02-20', NULL);


-- =====================================
-- 9. HANDLES
-- =====================================
INSERT INTO Handles
(staff_ID, container_ID, handling_date, handling_status)
VALUES
(3, 101, '2026-11-20 08:00:00', 'Loaded'),
(5, 101, '2026-11-20 10:00:00', 'Inspected'),
(6, 102, '2026-11-21 09:00:00', 'Unloaded'),
(3, 103, '2026-11-21 11:00:00', 'Loaded'),
(5, 104, '2026-11-22 08:30:00', 'Inspected'),
(6, 105, '2026-11-22 10:00:00', 'Loaded'),
(3, 106, '2026-11-23 09:00:00', 'Unloaded'),
(5, 107, '2026-11-23 12:00:00', 'Inspected'),
(6, 108, '2026-11-24 08:00:00', 'Loaded'),
(3, 109, '2026-11-24 11:00:00', 'Unloaded'),
(5, 110, '2026-11-25 09:00:00', 'Inspected'),
(6, 111, '2026-11-25 13:00:00', 'Loaded'),
(3, 112, '2026-11-26 08:00:00', 'Unloaded'),
(5, 102, '2026-11-26 10:00:00', 'Inspected'),
(6, 101, '2026-11-27 09:00:00', 'Loaded');


-- =====================================
-- 10. CREW MEMBER PHONES
-- =====================================
INSERT INTO CrewMemberPhones
(crew_ID, phone_number)
VALUES
(1, '01010000001'),
(1, '01010000002'),
(2, '01020000001'),
(3, '01030000001'),
(4, '01040000001'),
(5, '01050000001'),
(6, '01060000001'),
(7, '01070000001'),
(8, '01080000001');


-- =====================================
-- 11. SUPPLIER PHONES
-- =====================================
INSERT INTO SupplierPhones
(supplier_ID, phone_number)
VALUES
(1, '0222000001'),
(1, '0222000002'),
(2, '0223000001'),
(3, '0224000001'),
(4, '0225000001');


-- =====================================
-- 12. IMPORTER PHONES
-- =====================================
INSERT INTO ImporterPhones
(importer_ID, phone_number)
VALUES
(1, '0233000001'),
(1, '0233000002'),
(2, '0234000001'),
(3, '0235000001'),
(4, '0236000001');

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
