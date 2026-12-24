using Microsoft.EntityFrameworkCore;
using PersonalExpense.Api.Models;

namespace PersonalExpense.Api.Data;

/// <summary>
/// Cầu nối giữa code C# (Entity Framework Core) và cơ sở dữ liệu SQL Server.
/// </summary>
public class AppDbContext : DbContext
{
    /// <summary>
    /// Hàm khởi tạo nhận cấu hình kết nối (Connection String, SQL Provider) từ Program.cs.
    /// </summary>
    public AppDbContext(DbContextOptions<AppDbContext> options) : base(options) { }

    /// <summary>
    /// Đại diện cho bảng Expenses trong SQL Server.
    /// </summary>
    public DbSet<Expense> Expenses => Set<Expense>();
}