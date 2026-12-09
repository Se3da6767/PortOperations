using PortOperations.Models;

var builder = WebApplication.CreateBuilder(args);
builder.Services.AddControllersWithViews();
builder.Services.AddScoped<PortDatabase>();
var app = builder.Build();

app.UseStaticFiles();
app.MapControllerRoute("default", "{controller=Data}/{action=Index}");
app.Run();
