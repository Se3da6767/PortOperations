# Maritime Shipping and Port Operations

ASP.NET Core MVC (.NET 9) interface for the original **Port Operations** SQL Server database. The 12-table schema, original ERD, and 82 original sample records are included. The submitted source archive is preserved byte-for-byte in `Original/DB_Project_Original.zip`.

## Run on Windows

1. In SQL Server Management Studio (SSMS), connect to your SQL Server instance. Use a clean instance or a fresh database named `Port Operations` with no project tables already created.
2. Execute `Sql/Create_Tables.sql`, then `Sql/Insert_Sample_Data.sql` once. Run `Sql/Verify_Data.sql` to check the 12 expected counts and referential constraints.
3. Install the .NET 9 SDK. Open PowerShell in the folder containing `PortOperations.csproj` and run the commands below. Replace `YOUR_SQL_INSTANCE` with the server name used in SSMS, for example `localhost\SQLEXPRESS`.

```powershell
dotnet restore
dotnet build
dotnet user-secrets set "ConnectionStrings:PortOperations" 'Server=YOUR_SQL_INSTANCE;Database=Port Operations;Integrated Security=True;Encrypt=True;TrustServerCertificate=True;Connect Timeout=5'
dotnet run
```

4. Open `http://localhost:5090`. The launch profile sets the environment to Development so the project can load User Secrets. The example uses Windows Authentication and trusts a local development instance's certificate. Use a trusted certificate and disable that override in a deployed environment.

## What changed in the supplied SQL

- The creation script uses the original table and column definitions with the `dbo` schema made explicit. It creates the database if required and creates the tables in a transaction.
- The seed file retains the original data values. The broken column names `PortStaff.staff_role` and `PortVehicles.staff_ID` were corrected to match the original schema, `role` and `driver_staff_ID`. Seed loading is atomic.
- The five original JOIN reports are split into named batches for the C# interface. The vehicle report uses the submitted INNER JOIN and therefore shows the three vehicles with staff assignments.
- The standalone write examples now rethrow SQL errors after rollback. They contain demo IDs and change data. Use them on a disposable copy of the course sample database.

## Demonstrate the project

| Course requirement | Demonstration |
|---|---|
| Read and search | Open Data Management and search Containers for `12000.00`. |
| Insert into multiple tables | Add container 113 and its first handling event using vessel 1, supplier 1, importer 1, and staff 3. Check Containers and Handling Records. |
| Update multiple tables | Edit vessel 1, choose container 113, and update the fee and handling status. Check the vessel, container and handling tabs. |
| Delete from multiple tables | Delete the demo container and search the Containers and Handling Records tabs for 113. |
| JOIN reports | Open Query Management. The five original reports return 12, 12, 8, 15 and 3 rows on the unmodified sample. |
| Verify all records | Run `Sql/Verify_Data.sql` on the unmodified seed data. |
| Demonstrate SQL rollback | Execute `Sql/Transactions.sql` while ID 999 is unused. The first result contains the temporary row and the second is empty. |

The C# application uses ADO.NET and typed SQL parameters. Multi-table writes commit together. The project includes the original 82 sample rows, with 4–15 rows per table. If the course applies its suggested 50–100 sample rows per table as a minimum, additional data is required.
