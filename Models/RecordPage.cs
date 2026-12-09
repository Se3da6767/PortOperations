using System.Data;
using System.Globalization;

namespace PortOperations.Models;

public class RecordPage(PortTable table)
{
    public PortTable Table { get; } = table;
    public DataTable? Records { get; set; }
    public string? Search { get; set; }
    public string? Mode { get; set; }
    public string? Error { get; set; }
    public Dictionary<string, string> Values { get; set; } = new();
    public Dictionary<string, string[]> Choices { get; } = new();

    public static string Format(object value) => value switch
    {
        DateTime date => date.ToString("yyyy-MM-ddTHH:mm:ss.FFFFFFF", CultureInfo.InvariantCulture),
        DBNull => "",
        IFormattable item => item.ToString(null, CultureInfo.InvariantCulture) ?? "",
        _ => value.ToString() ?? ""
    };

    public static string Age(object value)
    {
        if (value is not DateTime birthDate) return "—";
        DateTime today = DateTime.Today;
        int age = today.Year - birthDate.Year;
        if (birthDate.AddYears(age) > today) age--;
        return age.ToString(CultureInfo.InvariantCulture);
    }
}
