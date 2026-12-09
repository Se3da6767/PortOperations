
USE [Port Operations];
GO

-- =========================================
-- ADD A NEW CONTAINER AND HANDLING RECORD
-- =========================================

DECLARE @NewContainerID INT = 113;
DECLARE @VesselID INT = 1;
DECLARE @SupplierID INT = 1;
DECLARE @ImporterID INT = 1;
DECLARE @StaffID INT = 3;

BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO Containers
    (
        container_ID,
        container_weight,
        cargo_type,
        customs_fee,
        vessel_ID,
        supplier_ID,
        importer_ID
    )
    VALUES
    (
        @NewContainerID,
        12500,
        'Medical Equipment',
        900,
        @VesselID,
        @SupplierID,
        @ImporterID
    );

    INSERT INTO Handles
    (
        staff_ID,
        container_ID,
        handling_date,
        handling_status
    )
    VALUES
    (
        @StaffID,
        @NewContainerID,
        GETDATE(),
        'Received'
    );

    COMMIT TRANSACTION;

    PRINT 'Container and handling record added successfully.';

END TRY
BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;

END CATCH;
GO
