
USE [Port Operations];
GO

-- =========================================
-- DELETE CONTAINER AND ITS HANDLING RECORDS
-- =========================================

DECLARE @ContainerID INT = 113;

BEGIN TRY
    BEGIN TRANSACTION;

    -- Delete related handling records first
    DELETE FROM Handles
    WHERE container_ID = @ContainerID;

    -- Delete the container
    DELETE FROM Containers
    WHERE container_ID = @ContainerID;

    COMMIT TRANSACTION;

    PRINT 'Container and related handling records deleted.';

END TRY
BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;

END CATCH;
GO


-- =========================================
-- DELETE CREW MEMBER AND DEPENDENTS
-- =========================================

DECLARE @CrewID INT = 8;

BEGIN TRY
    BEGIN TRANSACTION;

    -- Delete related dependents first
    DELETE FROM Dependents
    WHERE crew_ID = @CrewID;

    -- Delete related phone numbers
    DELETE FROM CrewMemberPhones
    WHERE crew_ID = @CrewID;

    -- Delete crew member
    DELETE FROM CrewMembers
    WHERE crew_ID = @CrewID;

    COMMIT TRANSACTION;

    PRINT 'Crew member and related records deleted.';

END TRY
BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;

END CATCH;
GO
