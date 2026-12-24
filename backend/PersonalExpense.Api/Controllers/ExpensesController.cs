using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using PersonalExpense.Api.Data;
using PersonalExpense.Api.Models;

namespace PersonalExpense.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
public class ExpensesController : ControllerBase
{
    private readonly AppDbContext _context;

    /// <summary>
    /// Nhận AppDbContext thông qua Dependency Injection để thao tác với SQL Server.
    /// </summary>
    public ExpensesController(AppDbContext context)
    {
        _context = context;
    }

    /// <summary>
    /// Kiểm tra xem backend có kết nối được tới SQL Server và database hay chưa.
    /// GET: api/expenses/check-connection
    /// </summary>
    [HttpGet("check-connection")]
    public async Task<IActionResult> CheckConnection()
    {
        try
        {
            var canConnect = await _context.Database.CanConnectAsync();
            if (canConnect)
            {
                return Ok(new { connected = true, message = "Kết nối SQL Server thành công!" });
            }

            return StatusCode(500, new { connected = false, message = "Không thể kết nối tới SQL Server." });
        }
        catch (Exception ex)
        {
            return StatusCode(500, new { connected = false, message = ex.Message });
        }
    }

    /// <summary>
    /// Lấy toàn bộ danh sách chi tiêu từ bảng Expenses.
    /// GET: api/expenses
    /// </summary>
    [HttpGet]
    public async Task<ActionResult<IEnumerable<Expense>>> GetAll()
    {
        return await _context.Expenses.ToListAsync();
    }

    /// <summary>
    /// Lấy chi tiết một khoản chi tiêu theo Id.
    /// GET: api/expenses/{id}
    /// </summary>
    [HttpGet("{id}")]
    public async Task<ActionResult<Expense>> GetById(int id)
    {
        var expense = await _context.Expenses.FindAsync(id);
        if (expense is null)
        {
            return NotFound();
        }

        return expense;
    }

    /// <summary>
    /// Thêm mới một khoản chi tiêu vào bảng Expenses.
    /// POST: api/expenses
    /// </summary>
    [HttpPost]
    public async Task<ActionResult<Expense>> Create(Expense expense)
    {
        _context.Expenses.Add(expense);
        await _context.SaveChangesAsync();
        return CreatedAtAction(nameof(GetById), new { id = expense.Id }, expense);
    }

    /// <summary>
    /// Cập nhật thông tin một khoản chi tiêu theo Id.
    /// PUT: api/expenses/{id}
    /// </summary>
    [HttpPut("{id}")]
    public async Task<IActionResult> Update(int id, Expense updated)
    {
        if (id != updated.Id)
        {
            return BadRequest("Id không khớp.");
        }

        var existing = await _context.Expenses.FindAsync(id);
        if (existing is null)
        {
            return NotFound();
        }

        existing.Title = updated.Title;
        existing.Amount = updated.Amount;
        existing.Category = updated.Category;
        existing.Date = updated.Date;
        existing.Note = updated.Note;

        await _context.SaveChangesAsync();
        return NoContent();
    }

    /// <summary>
    /// Xóa một khoản chi tiêu theo Id.
    /// DELETE: api/expenses/{id}
    /// </summary>
    [HttpDelete("{id}")]
    public async Task<IActionResult> Delete(int id)
    {
        var existing = await _context.Expenses.FindAsync(id);
        if (existing is null)
        {
            return NotFound();
        }

        _context.Expenses.Remove(existing);
        await _context.SaveChangesAsync();
        return NoContent();
    }
}