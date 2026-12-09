using System.Data;

namespace PortOperations.Models;

public record PortQuery(string Title, string Sql);
public record QueryPage(PortQuery[] Queries, int Selected, DataTable? Results, string? Error);
