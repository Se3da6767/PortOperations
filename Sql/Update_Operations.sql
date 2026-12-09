
USE [Port Operations];
GO

DECLARE @VesselID INT = 1;
DECLARE @ContainerID INT = 101;
DECLARE @StaffID INT = 3;

BEGIN TRY
    BEGIN TRANSACTION;

    -- Update vessel details
    UPDATE Vessels
    SET
        vessel_name = 'Pacific Voyager Updated',
        operational_status = 'Under Maintenance',
        scheduled_maintenance_date = '2027-03-01',
        departure_port = 'Alexandria',
        arrival_destination = 'Singapore'
    WHERE vessel_ID = @VesselID;

    -- Update linked container
    UPDATE Containers
    SET
        container_weight = 13000,
        customs_fee = 950
    WHERE container_ID = @ContainerID
      AND vessel_ID = @VesselID;

    -- Update handling status
    UPDATE Handles
    SET handling_status = 'Inspected'
    WHERE container_ID = @ContainerID
      AND staff_ID = @StaffID;

    COMMIT TRANSACTION;

    PRINT 'Records updated successfully.';

END TRY
BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;

END CATCH;
GO
