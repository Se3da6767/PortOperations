
USE [Port Operations];
GO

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
    999,
    5000,
    'Transaction Test',
    200,
    1,
    1,
    1
);

-- Check the inserted row
SELECT *
FROM Containers
WHERE container_ID = 999;

-- Undo the test
ROLLBACK TRANSACTION;

-- Confirm that the row no longer exists
SELECT *
FROM Containers
WHERE container_ID = 999;
GO
