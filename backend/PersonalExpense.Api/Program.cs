using Microsoft.EntityFrameworkCore;
using PersonalExpense.Api.Data;

var builder = WebApplication.CreateBuilder(args);

// Đăng ký các dịch vụ Controller và OpenAPI (Swagger)
builder.Services.AddControllers();
builder.Services.AddOpenApi();

// Đăng ký AppDbContext và kết nối tới SQL Server bằng chuỗi "DefaultConnection" trong appsettings.json
builder.Services.AddDbContext<AppDbContext>(options =>
    options.UseSqlServer(builder.Configuration.GetConnectionString("DefaultConnection")));

var app = builder.Build();

// Configure the HTTP request pipeline.
if (app.Environment.IsDevelopment())
{
    app.MapOpenApi();
}

app.UseHttpsRedirection();

app.UseAuthorization();

app.MapControllers();

app.Run();
