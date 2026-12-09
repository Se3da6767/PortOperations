using System.Data;
using System.Text.RegularExpressions;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using PortOperations.Models;

namespace PortOperations.Controllers;

public class QueriesController(PortDatabase database, ILogger<QueriesController> logger) : Controller
{
    [HttpGet]
    public IActionResult Index(int query = 0, bool run = false)
    {
        string script = System.IO.File.ReadAllText(Path.Combine(AppContext.BaseDirectory, "Sql", "Join_Queries.sql"));
        PortQuery[] queries = Regex.Split(script, @"(?m)^GO\s*$")
            .Where(batch => !string.IsNullOrWhiteSpace(batch))
            .Select(batch =>
            {
                string[] parts = batch.Trim().Split('\n', 2);
                return new PortQuery(parts[0].Trim()[3..], parts[1].Trim());
            }).ToArray();

        if (query < 0 || query >= queries.Length) return NotFound();
        DataTable? results = null;
        string? error = null;
        if (run)
        {
            try { results = database.Read(queries[query].Sql); }
            catch (SqlException ex)
            {
                logger.LogWarning("JOIN query failed. SQL error {Number}", ex.Number);
                error = "SQL Server could not run the query. Check the connection and table setup.";
            }
            catch (InvalidOperationException ex) { error = ex.Message; }
        }

        return View(new QueryPage(queries, query, results, error));
    }
}
