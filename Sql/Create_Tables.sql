USE [master];
GO
IF DB_ID(N'Port Operations') IS NULL
    EXEC(N'CREATE DATABASE [Port Operations]');
GO
USE [Port Operations];
SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

CREATE TABLE dbo.Vessels (
    vessel_ID INT PRIMARY KEY,
    vessel_name VARCHAR(100) NOT NULL,
    operational_status VARCHAR(50),
    scheduled_maintenance_date DATE,
    max_cargo_capacity INT,
    departure_date_time DATETIME2,
    departure_port VARCHAR(100),
    arrival_destination VARCHAR(100)
);


CREATE TABLE dbo.Suppliers (
    supplier_ID INT PRIMARY KEY,
    supplier_name VARCHAR(100) NOT NULL,
    contact_information VARCHAR(255),
    street VARCHAR(100),
    city VARCHAR(100),
    country VARCHAR(100)
);

CREATE TABLE dbo.Importers (
    importer_ID INT PRIMARY KEY,
    importer_name VARCHAR(100) NOT NULL,
    contact_information VARCHAR(255),
    street VARCHAR(100),
    city VARCHAR(100),
    country VARCHAR(100)
);

CREATE TABLE dbo.CrewMembers (
    crew_ID INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    role VARCHAR(100),
    salary DECIMAL(10,2),
    birth_date DATE,
    additional_details VARCHAR(500),

    vessel_ID INT NOT NULL,

    FOREIGN KEY (vessel_ID)
    REFERENCES dbo.Vessels(vessel_ID)
);


CREATE TABLE dbo.PortStaff (
    staff_ID INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    role VARCHAR(100),
    salary DECIMAL(10,2),
    additional_details VARCHAR(500),

    supervisor_staff_ID INT,

    FOREIGN KEY (supervisor_staff_ID)
    REFERENCES dbo.PortStaff(staff_ID)
);


CREATE TABLE dbo.Containers (
    container_ID INT PRIMARY KEY,
    container_weight DECIMAL(10,2),
    cargo_type VARCHAR(100),
    customs_fee DECIMAL(10,2),

    vessel_ID INT NOT NULL,
    supplier_ID INT NOT NULL,
    importer_ID INT NOT NULL,

    FOREIGN KEY (vessel_ID)
    REFERENCES dbo.Vessels(vessel_ID),

    FOREIGN KEY (supplier_ID)
    REFERENCES dbo.Suppliers(supplier_ID),

    FOREIGN KEY (importer_ID)
    REFERENCES dbo.Importers(importer_ID)
);




CREATE TABLE dbo.Dependents (
    crew_ID INT NOT NULL,
    dependent_name VARCHAR(100) NOT NULL,
    gender VARCHAR(20),
    birth_date DATE,

    PRIMARY KEY (crew_ID, dependent_name),

    FOREIGN KEY (crew_ID)
    REFERENCES dbo.CrewMembers(crew_ID)
    ON DELETE CASCADE
);




CREATE TABLE dbo.PortVehicles (
    vehicle_ID INT PRIMARY KEY,
    vehicle_type VARCHAR(100),
    last_maintenance_date DATE,
    next_maintenance_date DATE,

    driver_staff_ID INT,

    FOREIGN KEY (driver_staff_ID)
    REFERENCES dbo.PortStaff(staff_ID)
);



CREATE TABLE dbo.Handles (
    staff_ID INT NOT NULL,
    container_ID INT NOT NULL,
    handling_date DATETIME2 NOT NULL,
    handling_status VARCHAR(100),

    PRIMARY KEY (staff_ID, container_ID, handling_date),

    FOREIGN KEY (staff_ID)
    REFERENCES dbo.PortStaff(staff_ID),

    FOREIGN KEY (container_ID)
    REFERENCES dbo.Containers(container_ID)
);




CREATE TABLE dbo.CrewMemberPhones (
    crew_ID INT NOT NULL,
    phone_number VARCHAR(30) NOT NULL,

    PRIMARY KEY (crew_ID, phone_number),

    FOREIGN KEY (crew_ID)
    REFERENCES dbo.CrewMembers(crew_ID)
    ON DELETE CASCADE
);



CREATE TABLE dbo.SupplierPhones (
    supplier_ID INT NOT NULL,
    phone_number VARCHAR(30) NOT NULL,

    PRIMARY KEY (supplier_ID, phone_number),

    FOREIGN KEY (supplier_ID)
    REFERENCES dbo.Suppliers(supplier_ID)
    ON DELETE CASCADE
);



CREATE TABLE dbo.ImporterPhones (
    importer_ID INT NOT NULL,
    phone_number VARCHAR(30) NOT NULL,

    PRIMARY KEY (importer_ID, phone_number),

    FOREIGN KEY (importer_ID)
    REFERENCES dbo.Importers(importer_ID)
    ON DELETE CASCADE
);

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
