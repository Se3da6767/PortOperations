using System.Data;

namespace PortOperations.Models;

public record Column(string Name, string Label, SqlDbType Type, bool Key, bool Required, int Length, string? References);
public record PortTable(string Name, string Title, Column[] Columns);

public static class Catalog
{
    public static readonly PortTable[] Tables =
    [
        new("Vessels", "Vessels",
        [
            new("vessel_ID", "Vessel ID", SqlDbType.Int, true, true, 0, null),
            new("vessel_name", "Vessel name", SqlDbType.VarChar, false, true, 100, null),
            new("operational_status", "Operational status", SqlDbType.VarChar, false, false, 50, null),
            new("scheduled_maintenance_date", "Scheduled maintenance date", SqlDbType.Date, false, false, 0, null),
            new("max_cargo_capacity", "Max cargo capacity", SqlDbType.Int, false, false, 0, null),
            new("departure_date_time", "Departure date time", SqlDbType.DateTime2, false, false, 0, null),
            new("departure_port", "Departure port", SqlDbType.VarChar, false, false, 100, null),
            new("arrival_destination", "Arrival destination", SqlDbType.VarChar, false, false, 100, null)
        ]),
        new("Containers", "Containers",
        [
            new("container_ID", "Container ID", SqlDbType.Int, true, true, 0, null),
            new("container_weight", "Container weight", SqlDbType.Decimal, false, false, 0, null),
            new("cargo_type", "Cargo type", SqlDbType.VarChar, false, false, 100, null),
            new("customs_fee", "Customs fee", SqlDbType.Decimal, false, false, 0, null),
            new("vessel_ID", "Vessel ID", SqlDbType.Int, false, true, 0, "Vessels"),
            new("supplier_ID", "Supplier ID", SqlDbType.Int, false, true, 0, "Suppliers"),
            new("importer_ID", "Importer ID", SqlDbType.Int, false, true, 0, "Importers")
        ]),
        new("CrewMembers", "Crew Members",
        [
            new("crew_ID", "Crew ID", SqlDbType.Int, true, true, 0, null),
            new("full_name", "Full name", SqlDbType.VarChar, false, true, 100, null),
            new("role", "Role", SqlDbType.VarChar, false, false, 100, null),
            new("salary", "Salary", SqlDbType.Decimal, false, false, 0, null),
            new("birth_date", "Birth date", SqlDbType.Date, false, false, 0, null),
            new("additional_details", "Additional details", SqlDbType.VarChar, false, false, 500, null),
            new("vessel_ID", "Vessel ID", SqlDbType.Int, false, true, 0, "Vessels")
        ]),
        new("Dependents", "Dependents",
        [
            new("crew_ID", "Crew ID", SqlDbType.Int, true, true, 0, "CrewMembers"),
            new("dependent_name", "Dependent name", SqlDbType.VarChar, true, true, 100, null),
            new("gender", "Gender", SqlDbType.VarChar, false, false, 20, null),
            new("birth_date", "Birth date", SqlDbType.Date, false, false, 0, null)
        ]),
        new("PortStaff", "Port Staff",
        [
            new("staff_ID", "Staff ID", SqlDbType.Int, true, true, 0, null),
            new("full_name", "Full name", SqlDbType.VarChar, false, true, 100, null),
            new("role", "Role", SqlDbType.VarChar, false, false, 100, null),
            new("salary", "Salary", SqlDbType.Decimal, false, false, 0, null),
            new("additional_details", "Additional details", SqlDbType.VarChar, false, false, 500, null),
            new("supervisor_staff_ID", "Supervisor staff ID", SqlDbType.Int, false, false, 0, "PortStaff")
        ]),
        new("Suppliers", "Suppliers",
        [
            new("supplier_ID", "Supplier ID", SqlDbType.Int, true, true, 0, null),
            new("supplier_name", "Supplier name", SqlDbType.VarChar, false, true, 100, null),
            new("contact_information", "Contact information", SqlDbType.VarChar, false, false, 255, null),
            new("street", "Street", SqlDbType.VarChar, false, false, 100, null),
            new("city", "City", SqlDbType.VarChar, false, false, 100, null),
            new("country", "Country", SqlDbType.VarChar, false, false, 100, null)
        ]),
        new("Importers", "Importers",
        [
            new("importer_ID", "Importer ID", SqlDbType.Int, true, true, 0, null),
            new("importer_name", "Importer name", SqlDbType.VarChar, false, true, 100, null),
            new("contact_information", "Contact information", SqlDbType.VarChar, false, false, 255, null),
            new("street", "Street", SqlDbType.VarChar, false, false, 100, null),
            new("city", "City", SqlDbType.VarChar, false, false, 100, null),
            new("country", "Country", SqlDbType.VarChar, false, false, 100, null)
        ]),
        new("PortVehicles", "Port Vehicles",
        [
            new("vehicle_ID", "Vehicle ID", SqlDbType.Int, true, true, 0, null),
            new("vehicle_type", "Vehicle type", SqlDbType.VarChar, false, false, 100, null),
            new("last_maintenance_date", "Last maintenance date", SqlDbType.Date, false, false, 0, null),
            new("next_maintenance_date", "Next maintenance date", SqlDbType.Date, false, false, 0, null),
            new("driver_staff_ID", "Driver staff ID", SqlDbType.Int, false, false, 0, "PortStaff")
        ]),
        new("Handles", "Handling Records",
        [
            new("staff_ID", "Staff ID", SqlDbType.Int, true, true, 0, "PortStaff"),
            new("container_ID", "Container ID", SqlDbType.Int, true, true, 0, "Containers"),
            new("handling_date", "Handling date", SqlDbType.DateTime2, true, true, 0, null),
            new("handling_status", "Handling status", SqlDbType.VarChar, false, false, 100, null)
        ]),
        new("CrewMemberPhones", "Crew Phones",
        [
            new("crew_ID", "Crew ID", SqlDbType.Int, true, true, 0, "CrewMembers"),
            new("phone_number", "Phone number", SqlDbType.VarChar, true, true, 30, null)
        ]),
        new("SupplierPhones", "Supplier Phones",
        [
            new("supplier_ID", "Supplier ID", SqlDbType.Int, true, true, 0, "Suppliers"),
            new("phone_number", "Phone number", SqlDbType.VarChar, true, true, 30, null)
        ]),
        new("ImporterPhones", "Importer Phones",
        [
            new("importer_ID", "Importer ID", SqlDbType.Int, true, true, 0, "Importers"),
            new("phone_number", "Phone number", SqlDbType.VarChar, true, true, 30, null)
        ])
    ];

    public static PortTable? Find(string name) =>
        Array.Find(Tables, table => table.Name == name);
}
