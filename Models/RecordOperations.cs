using System.Data;
using System.Globalization;
using Microsoft.Data.SqlClient;

namespace PortOperations.Models;

// Table and column names come only from Catalog. User input is sent as SQL parameters.
public static class RecordOperations
{
    public static SqlParameter Parameter(Column column, string? input, string prefix = "")
    {
        var parameter = new SqlParameter("@" + prefix + column.Name, column.Type);
        string value = input?.Trim() ?? "";
        if (column.Type == SqlDbType.VarChar)
            parameter.Size = column.Length;
        if (column.Type == SqlDbType.DateTime2) parameter.Scale = 7;
        if (column.Type == SqlDbType.Decimal)
        {
            parameter.Precision = 10;
            parameter.Scale = 2;
        }

        if (value.Length == 0)
        {
            if (column.Required) throw new InvalidOperationException(column.Label + " is required.");
            parameter.Value = DBNull.Value;
            return parameter;
        }

        switch (column.Type)
        {
            case SqlDbType.Int:
                if (!int.TryParse(value, NumberStyles.Integer, CultureInfo.InvariantCulture, out int integer))
                    throw new InvalidOperationException(column.Label + " must be a whole number.");
                parameter.Value = integer;
                break;
            case SqlDbType.Decimal:
                if (!decimal.TryParse(value, NumberStyles.AllowDecimalPoint | NumberStyles.AllowLeadingSign,
                        CultureInfo.InvariantCulture, out decimal amount) ||
                    Math.Abs(amount) >= 100000000 || decimal.Round(amount, 2) != amount)
                    throw new InvalidOperationException(column.Label + " must fit a decimal with up to two decimal places.");
                parameter.Value = amount;
                break;
            case SqlDbType.Date:
            case SqlDbType.DateTime2:
                string[] formats = column.Type == SqlDbType.Date
                    ? ["yyyy-MM-dd"]
                    : ["yyyy-MM-ddTHH:mm", "yyyy-MM-ddTHH:mm:ss", "yyyy-MM-ddTHH:mm:ss.FFFFFFF"];
                if (!DateTime.TryParseExact(value, formats, CultureInfo.InvariantCulture, DateTimeStyles.None, out DateTime date))
                    throw new InvalidOperationException(column.Label + " must be a valid date.");
                parameter.Value = date;
                break;
            default:
                if (value.Length > column.Length)
                    throw new InvalidOperationException(column.Label + " cannot exceed " + column.Length + " characters.");
                parameter.Value = value;
                break;
        }

        return parameter;
    }

    public static string KeyFilter(PortTable table) =>
        string.Join(" AND ", table.Columns.Where(c => c.Key).Select(c => $"[{c.Name}] = @{c.Name}"));

    public static void Save(PortDatabase database, PortTable table, string mode, Dictionary<string, string> values)
    {
        var columns = table.Columns;
        if (mode == "delete") columns = columns.Where(c => c.Key).ToArray();
        SqlParameter[] parameters = columns.Select(c => Parameter(c, values.GetValueOrDefault(c.Name))).ToArray();

        using var connection = database.Open();
        using var transaction = connection.BeginTransaction(IsolationLevel.Serializable);
        if (mode == "add")
        {
            string fields = string.Join(", ", columns.Select(c => $"[{c.Name}]"));
            string placeholders = string.Join(", ", parameters.Select(p => p.ParameterName));
            PortDatabase.Execute(transaction, $"INSERT INTO dbo.[{table.Name}] ({fields}) VALUES ({placeholders})", parameters);
            InsertRelated(transaction, table.Name, values);
        }
        else if (mode == "edit")
        {
            string assignments = string.Join(", ", columns.Where(c => !c.Key).Select(c => $"[{c.Name}] = @{c.Name}"));
            PortDatabase.RequireChange(PortDatabase.Execute(transaction,
                $"UPDATE dbo.[{table.Name}] SET {assignments} WHERE {KeyFilter(table)}", parameters),
                "This record no longer exists.");
            if (table.Name == "Vessels") UpdateVesselCargo(transaction, values);
        }
        else
        {
            DeleteRelated(transaction, table.Name, values);
            PortDatabase.RequireChange(PortDatabase.Execute(transaction,
                $"DELETE FROM dbo.[{table.Name}] WHERE {KeyFilter(table)}", parameters),
                "This record no longer exists.");
        }

        transaction.Commit();
    }

    private static SqlParameter Value(string name, SqlDbType type, Dictionary<string, string> values, int length = 0,
        bool required = true) => Parameter(new Column(name, name.Replace('_', ' '), type, false, required, length, null),
            values.GetValueOrDefault(name));

    private static void InsertRelated(SqlTransaction transaction, string table, Dictionary<string, string> values)
    {
        if (table == "Containers")
        {
            PortDatabase.Execute(transaction, """
                INSERT INTO dbo.Handles (staff_ID, container_ID, handling_date, handling_status)
                VALUES (@staff_ID, @container_ID, @handling_date, @handling_status)
                """, Value("staff_ID", SqlDbType.Int, values), Value("container_ID", SqlDbType.Int, values),
                Value("handling_date", SqlDbType.DateTime2, values), Value("handling_status", SqlDbType.VarChar, values, 100));
        }

        if (table is "CrewMembers" or "Suppliers" or "Importers")
        {
            string owner = table == "CrewMembers" ? "crew_ID" : table == "Suppliers" ? "supplier_ID" : "importer_ID";
            string phones = table == "CrewMembers" ? "CrewMemberPhones" : table == "Suppliers" ? "SupplierPhones" : "ImporterPhones";
            bool required = table == "CrewMembers";
            if (!required && string.IsNullOrWhiteSpace(values.GetValueOrDefault("phone_number"))) return;
            PortDatabase.Execute(transaction, $"INSERT INTO dbo.[{phones}] ([{owner}], phone_number) VALUES (@{owner}, @phone_number)",
                Value(owner, SqlDbType.Int, values), Value("phone_number", SqlDbType.VarChar, values, 30));
        }
    }

    private static void UpdateVesselCargo(SqlTransaction transaction, Dictionary<string, string> values)
    {
        bool hasContainer = !string.IsNullOrWhiteSpace(values.GetValueOrDefault("linked_container_ID"));
        bool hasWeight = !string.IsNullOrWhiteSpace(values.GetValueOrDefault("container_weight"));
        bool hasFee = !string.IsNullOrWhiteSpace(values.GetValueOrDefault("customs_fee"));
        bool hasStatus = !string.IsNullOrWhiteSpace(values.GetValueOrDefault("handling_status"));
        if (!hasContainer && !hasWeight && !hasFee && !hasStatus) return;
        if (!hasContainer || (!hasWeight && !hasFee && !hasStatus))
            throw new InvalidOperationException("Choose a linked container and supply at least one cargo or handling change.");

        PortDatabase.RequireChange(PortDatabase.Execute(transaction, """
            UPDATE dbo.Containers
            SET container_weight = COALESCE(@container_weight, container_weight),
                customs_fee = COALESCE(@customs_fee, customs_fee)
            WHERE container_ID = @linked_container_ID AND vessel_ID = @vessel_ID
            """, Value("container_weight", SqlDbType.Decimal, values, required: false),
            Value("customs_fee", SqlDbType.Decimal, values, required: false),
            Value("linked_container_ID", SqlDbType.Int, values), Value("vessel_ID", SqlDbType.Int, values)),
            "The chosen container is not assigned to this vessel.");

        if (hasStatus)
            PortDatabase.RequireChange(PortDatabase.Execute(transaction, """
                UPDATE dbo.Handles SET handling_status = @handling_status
                WHERE container_ID = @linked_container_ID
                """, Value("handling_status", SqlDbType.VarChar, values, 100),
                Value("linked_container_ID", SqlDbType.Int, values)),
                "The chosen container has no handling records.");
    }

    private static void DeleteRelated(SqlTransaction transaction, string table, Dictionary<string, string> values)
    {
        if (table == "Containers")
            PortDatabase.Execute(transaction, "DELETE FROM dbo.Handles WHERE container_ID = @container_ID",
                Value("container_ID", SqlDbType.Int, values));

        if (table == "CrewMemberPhones")
        {
            using var command = new SqlCommand("""
                SELECT COUNT(*) FROM dbo.CrewMemberPhones WITH (UPDLOCK, HOLDLOCK) WHERE crew_ID = @crew_ID
                """, transaction.Connection!, transaction);
            command.Parameters.Add(Value("crew_ID", SqlDbType.Int, values));
            if ((int)command.ExecuteScalar()! <= 1)
                throw new InvalidOperationException("A crew member must retain at least one phone number.");
        }
    }
}
