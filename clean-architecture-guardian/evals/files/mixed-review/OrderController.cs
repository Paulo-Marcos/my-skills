using Microsoft.AspNetCore.Mvc;
using MyApp.Infrastructure.Persistence;

namespace MyApp.Api.Controllers;

// Entidade do domínio (anêmica)
public class Order
{
    public int Id { get; set; }
    public string Status { get; set; } = "New";
    public string CustomerEmail { get; set; } = "";
    public List<OrderItem> Items { get; set; } = new();
    public decimal Total { get; set; }
}

public class OrderItem
{
    public decimal Price { get; set; }
    public int Quantity { get; set; }
}

[ApiController]
[Route("orders")]
public class OrderController : ControllerBase
{
    private readonly AppDbContext _db;
    public OrderController(AppDbContext db) => _db = db;

    [HttpPost("{id}/confirm")]
    public IActionResult Confirm(int id)
    {
        var order = _db.Orders.First(o => o.Id == id);

        // regras de negócio no controller
        if (order.Items.Count == 0)
            return BadRequest("pedido vazio");
        if (order.Status != "New")
            return BadRequest("pedido já processado");

        decimal total = 0;
        foreach (var item in order.Items)
            total += item.Price * item.Quantity;

        if (total > 5000 && order.CustomerEmail.EndsWith("@vip.com"))
            total = total * 0.9m; // desconto VIP

        order.Total = total;
        order.Status = "Confirmed";
        _db.SaveChanges();
        return Ok(order);
    }
}
