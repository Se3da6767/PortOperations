using System.Data;
using Microsoft.Data.SqlClient;

namespace PortOperations.Models;

public class PortDatabase(IConfiguration configuration)
{
    public SqlConnection Open()
    {
        string? connectionString = configuration.GetConnectionString("PortOperations");
        if (string.IsNullOrWhiteSpace(connectionString))
            throw new InvalidOperationException("Configure the PortOperations connection string and restart the app.");

        var connection = new SqlConnection(connectionString);
        try
        {
            connection.Open();
            return connection;
        }
        catch
        {
            connection.Dispose();
            throw;
        }
    }

    public DataTable Read(string sql, IEnumerable<SqlParameter>? parameters = null)
    {
        using var connection = Open();
        using var command = new SqlCommand(sql, connection);
        if (parameters != null)
            command.Parameters.AddRange(parameters.ToArray());
        using var reader = command.ExecuteReader();
        var table = new DataTable();
        table.Load(reader);
        return table;
    }

    public static int Execute(SqlTransaction transaction, string sql, params SqlParameter[] parameters)
    {
        using var command = new SqlCommand(sql, transaction.Connection!, transaction);
        command.Parameters.AddRange(parameters);
        return command.ExecuteNonQuery();
    }

    public static void RequireChange(int rows, string message)
    {
        if (rows < 1)
            throw new InvalidOperationException(message);
    }
}
