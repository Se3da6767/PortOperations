using System.Data;
using System.Globalization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using PortOperations.Models;

namespace PortOperations.Controllers;

public class DataController(PortDatabase database, ILogger<DataController> logger) : Controller
{
    [HttpGet]
    public IActionResult Index(string entity = "Vessels", string? search = null, string? mode = null, string[]? key = null)
    {
        PortTable? table = Catalog.Find(entity);
        if (table == null || mode is not (null or "add" or "edit" or "delete")) return NotFound();
        if (mode == "edit" && table.Columns.All(c => c.Key)) return NotFound();
        var page = new RecordPage(table) { Search = search?.Trim(), Mode = mode };
        try
        {
            LoadRecords(page);
            if (mode is "edit" or "delete")
            {
                Column[] keys = table.Columns.Where(c => c.Key).ToArray();
                if (key == null || key.Length != keys.Length) return BadRequest("A complete record key is required.");
                var parameters = keys.Select((c, i) => RecordOperations.Parameter(c, key[i]));
                DataTable selected = database.Read($"SELECT * FROM dbo.[{table.Name}] WHERE {RecordOperations.KeyFilter(table)}", parameters);
                if (selected.Rows.Count == 0) return NotFound();
                foreach (Column column in table.Columns)
                {
                    object value = selected.Rows[0][column.Name];
                    page.Values[column.Name] = column.Type == SqlDbType.Date && value is DateTime date
                        ? date.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture) : RecordPage.Format(value);
                }
            }
            LoadChoices(page);
        }
        catch (SqlException ex) { page.Error = DatabaseError(ex); page.Mode = null; }
        catch (InvalidOperationException ex) { page.Error = ex.Message; page.Mode = null; }

        return View(page);
    }

    [HttpPost]
    [ValidateAntiForgeryToken]
    public IActionResult Save(string entity, string mode, Dictionary<string, string> values)
    {
        PortTable? table = Catalog.Find(entity);
        if (table == null || mode is not ("add" or "edit" or "delete")) return NotFound();
        if (mode == "edit" && table.Columns.All(c => c.Key)) return NotFound();
        if (!ModelState.IsValid) return BadRequest("Invalid record form.");

        var page = new RecordPage(table) { Mode = mode, Values = values };
        try
        {
            RecordOperations.Save(database, table, mode, values);
            TempData["Notice"] = mode == "delete" ? "Record deleted." : "Record saved.";
            return RedirectToAction(nameof(Index), new { entity });
        }
        catch (SqlException ex) { page.Error = DatabaseError(ex); }
        catch (InvalidOperationException ex) { page.Error = ex.Message; }

        try { LoadRecords(page); LoadChoices(page); }
        catch (SqlException ex) { logger.LogWarning("Could not reload record data. SQL error {Number}", ex.Number); }
        catch (InvalidOperationException) { }
        return View("Index", page);
    }

    private void LoadRecords(RecordPage page)
    {
        var table = page.Table;
        string filter = "";
        SqlParameter[] parameters = [];
        if (!string.IsNullOrWhiteSpace(page.Search))
        {
            if (page.Search.Length > 100) throw new InvalidOperationException("Search is limited to 100 characters.");
            filter = " WHERE " + string.Join(" OR ", table.Columns.Select(c =>
                $"CHARINDEX(@search, CONVERT(nvarchar(500), [{c.Name}], 126)) > 0"));
            parameters = [new SqlParameter("@search", SqlDbType.NVarChar, 100) { Value = page.Search }];
        }

        string sort = string.Join(", ", table.Columns.Where(c => c.Key).Select(c => "[" + c.Name + "]"));
        string fields = table.Name switch
        {
            "Suppliers" => "p.*, COALESCE((SELECT SUM(customs_fee) FROM dbo.Containers WHERE supplier_ID = p.supplier_ID), 0) AS total_customs_fee",
            "Importers" => "p.*, COALESCE((SELECT SUM(customs_fee) FROM dbo.Containers WHERE importer_ID = p.importer_ID), 0) AS total_customs_fee",
            _ => "p.*"
        };
        page.Records = database.Read($"SELECT {fields} FROM dbo.[{table.Name}] AS p{filter} ORDER BY {sort}", parameters);
    }

    private void LoadChoices(RecordPage page)
    {
        if (page.Mode is not ("add" or "edit")) return;
        foreach (Column column in page.Table.Columns.Where(c => c.References != null && (page.Mode == "add" || !c.Key)))
        {
            PortTable target = Catalog.Find(column.References!)!;
            Column key = target.Columns.First(c => c.Key);
            Column label = target.Columns[1];
            DataTable choices = database.Read($"SELECT [{key.Name}], [{label.Name}] FROM dbo.[{target.Name}] ORDER BY [{key.Name}]");
            page.Choices[column.Name] = choices.Rows.Cast<DataRow>().Select(r =>
                RecordPage.Format(r[0]) + " · " + RecordPage.Format(r[1])).ToArray();
        }

        if (page.Mode == "add" && page.Table.Name == "Containers")
        {
            var staff = database.Read("SELECT staff_ID, full_name FROM dbo.PortStaff ORDER BY staff_ID");
            page.Choices["staff_ID"] = staff.Rows.Cast<DataRow>().Select(r => $"{r[0]} · {r[1]}").ToArray();
        }

        if (page.Mode == "edit" && page.Table.Name == "Vessels")
        {
            Column vesselId = page.Table.Columns.First();
            var vessel = RecordOperations.Parameter(vesselId, page.Values.GetValueOrDefault("vessel_ID"));
            var containers = database.Read("SELECT container_ID, cargo_type FROM dbo.Containers WHERE vessel_ID = @vessel_ID ORDER BY container_ID", [vessel]);
            page.Choices["linked_container_ID"] = containers.Rows.Cast<DataRow>().Select(r => $"{r[0]} · {r[1]}").ToArray();
        }
    }

    private string DatabaseError(SqlException exception)
    {
        logger.LogWarning("Data operation failed. SQL error {Number}", exception.Number);
        return exception.Number switch
        {
            2627 or 2601 => "A record already uses this key.",
            547 => "A selected reference is missing or related records prevent this change.",
            1205 => "Another change was in progress. Please try again.",
            _ => "SQL Server could not complete the operation. Check the instance, database, permissions, and connection settings."
        };
    }
}
