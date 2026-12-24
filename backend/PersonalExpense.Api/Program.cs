using Microsoft.EntityFrameworkCore;
using PersonalExpense.Api.Data;

var builder = WebApplication.CreateBuilder(args);

// Đăng ký các dịch vụ Controller và OpenAPI (Swagger)
builder.Services.AddControllers();
builder.Services.AddOpenApi();

// Cho phép Frontend (Flutter Web / Mobile) gọi API mà không bị chặn CORS
builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowAll", policy =>
        policy.AllowAnyOrigin()
              .AllowAnyHeader()
              .AllowAnyMethod());
});

// Đăng ký AppDbContext và kết nối tới SQL Server bằng chuỗi "DefaultConnection" trong appsettings.json
builder.Services.AddDbContext<AppDbContext>(options =>
    options.UseSqlServer(builder.Configuration.GetConnectionString("DefaultConnection")));

var app = builder.Build();

// Configure the HTTP request pipeline.
if (app.Environment.IsDevelopment())
{
    app.MapOpenApi();
}
else
{
    app.UseHttpsRedirection();
}

app.UseCors("AllowAll");

app.UseAuthorization();

app.MapControllers();

app.Run();
