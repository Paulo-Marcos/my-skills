// Contexto e entidades de um app de carteira de investimentos (.NET 9 / EF Core / SQLite).
// Esse é o estado atual do código — gostaria de uma revisão crítica.
using Microsoft.EntityFrameworkCore;

namespace Investments.Infrastructure;

public class Account
{
    public int Id { get; set; }
    public string Name { get; set; } = "";
    public virtual List<Trade> Trades { get; set; } = new();
}

public class Asset
{
    public int Id { get; set; }
    public string Ticker { get; set; } = "";   // ex.: PETR4 — deve ser único, validado no service
    public string Name { get; set; } = "";
    public virtual List<Trade> Trades { get; set; } = new();
}

public class Trade
{
    public int Id { get; set; }
    public int AccountId { get; set; }
    public int AssetId { get; set; }
    public DateTime TradedOn { get; set; }
    public string Side { get; set; } = "";     // "BUY" / "SELL"
    public double Quantity { get; set; }
    public double Price { get; set; }          // preço unitário
    public double TotalAmount { get; set; }    // Quantity * Price
    public virtual Account Account { get; set; } = null!;
    public virtual Asset Asset { get; set; } = null!;
}

public class TradingDbContext : DbContext
{
    public DbSet<Account> Accounts => Set<Account>();
    public DbSet<Asset> Assets => Set<Asset>();
    public DbSet<Trade> Trades => Set<Trade>();

    protected override void OnConfiguring(DbContextOptionsBuilder options)
    {
        options.UseSqlite("Data Source=investments.db");
        options.UseLazyLoadingProxies();
    }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<Account>().HasKey(a => a.Id);
        modelBuilder.Entity<Account>().Property(a => a.Name).HasMaxLength(120);

        modelBuilder.Entity<Asset>().HasKey(a => a.Id);
        modelBuilder.Entity<Asset>().Property(a => a.Ticker).HasMaxLength(12);

        modelBuilder.Entity<Trade>().HasKey(t => t.Id);
        modelBuilder.Entity<Trade>().HasOne(t => t.Account).WithMany(a => a.Trades);
        modelBuilder.Entity<Trade>().HasOne(t => t.Asset).WithMany(a => a.Trades);
    }
}

public class TradeReportService
{
    private readonly TradingDbContext _db;
    public TradeReportService(TradingDbContext db) => _db = db;

    // Lista as últimas operações com o nome da conta para o dashboard.
    public List<string> GetRecentTradeLines(int page)
    {
        var trades = _db.Trades
            .OrderByDescending(t => t.TradedOn)
            .Skip(page * 50)
            .Take(50)
            .ToList();

        var lines = new List<string>();
        foreach (var t in trades)
            lines.Add($"{t.TradedOn:d} {t.Account.Name} {t.Side} {t.Quantity} @ {t.Price}");
        return lines;
    }

    // Total investido na conta.
    public double GetTotalInvested(int accountId)
    {
        return _db.Trades.Where(t => t.AccountId == accountId).Sum(t => t.TotalAmount);
    }
}
