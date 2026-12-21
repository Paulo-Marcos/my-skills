using System.Net.Http;
using System.Text.Json;
using MyApp.Infrastructure.Persistence; // EF DbContext

namespace MyApp.Domain.Quotes;

// "Serviço de domínio" que atualiza o preço de uma posição a partir de uma API de cotações.
public class PriceService
{
    private readonly HttpClient _http = new HttpClient();
    private readonly AppDbContext _db;

    public PriceService(AppDbContext db)
    {
        _db = db;
    }

    public async Task UpdateLatestPrice(string ticker)
    {
        // busca a cotação
        var json = await _http.GetStringAsync(
            $"https://quotes.example.com/api/quote/{ticker}?token=" + Environment.GetEnvironmentVariable("QUOTES_API_TOKEN"));
        using var doc = JsonDocument.Parse(json);
        var price = doc.RootElement.GetProperty("results")[0].GetProperty("regularMarketPrice").GetDecimal();

        // regra de negócio: nunca aceitar preço <= 0
        if (price <= 0)
            throw new Exception("preço inválido");

        var position = _db.Positions.First(p => p.Ticker == ticker);
        position.LastPrice = price;
        position.MarketValue = price * position.Quantity; // cálculo de negócio aqui
        _db.SaveChanges();
    }
}
