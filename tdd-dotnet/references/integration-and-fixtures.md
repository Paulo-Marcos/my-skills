# Testes de integração de API + fixtures

Topo da pirâmide: **poucos** testes, mas que provam o contrato HTTP ponta-a-ponta
(roteamento, serialização, status, persistência real). Use só quando o valor está
na integração — regra de negócio fica nos testes de domínio, que são mais baratos.

## Índice
- [Por que SQLite in-memory (e não o provider InMemory)](#por-que-sqlite-in-memory-e-não-o-provider-inmemory)
- [Fábrica + fixture compartilhada](#fábrica--fixture-compartilhada)
- [Teste de endpoint (sucesso + erros)](#teste-de-endpoint-sucesso--erros)
- [Trocar a porta externa real por um stub](#trocar-a-porta-externa-real-por-um-stub)
- [Cuidados com paralelismo no xUnit](#cuidados-com-paralelismo-no-xunit)

## Por que SQLite in-memory (e não o provider InMemory)

Use **SQLite com `DataSource=:memory:`** (engine relacional real, em memória), não o
provider `Microsoft.EntityFrameworkCore.InMemory`. O InMemory não aplica FKs,
unicidade nem transações — passaria testes que falhariam em produção. O SQLite
in-memory respeita os índices únicos do modelo (ex.: `Asset (OwnerId, Ticker)`,
`Quote (AssetId, Date)`) e a semântica relacional.

⚠️ A conexão in-memory **só vive enquanto está aberta**. Mantenha **uma** conexão
aberta pela duração da fixture; se fechar, o banco some.

## Fábrica + fixture compartilhada

```csharp
using System.Data.Common;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Data.Sqlite;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

public sealed class ApiFactory : WebApplicationFactory<Program>, IAsyncLifetime
{
    private DbConnection _connection = default!;

    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        builder.ConfigureServices(services =>
        {
            // remove o DbContext registrado pela app...
            services.RemoveAll<DbContextOptions<AppDbContext>>();

            // ...e registra um sobre a conexão SQLite in-memory mantida viva
            _connection = new SqliteConnection("DataSource=:memory:");
            _connection.Open();
            services.AddDbContext<AppDbContext>(o => o.UseSqlite(_connection));
        });
    }

    public async Task InitializeAsync()
    {
        using var scope = Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
        await db.Database.EnsureCreatedAsync();   // cria schema a partir do modelo
        await SeedAsync(db);                      // Owner padrão + dados imutáveis
    }

    public new async Task DisposeAsync()
    {
        await _connection.DisposeAsync();
        await base.DisposeAsync();
    }

    private static async Task SeedAsync(AppDbContext db) { /* Owner padrão, ativos */ }
}
```

## Teste de endpoint (sucesso + erros)

Compartilhe a fábrica cara uma vez por classe com `IClassFixture<ApiFactory>`.

```csharp
using System.Net;
using System.Net.Http.Json;
using AwesomeAssertions;
using Xunit;

public class OperationsEndpointsTests : IClassFixture<ApiFactory>
{
    private readonly HttpClient _client;
    public OperationsEndpointsTests(ApiFactory factory) => _client = factory.CreateClient();

    [Fact]
    public async Task PostOperation_ValidBuy_Returns201AndPersists()
    {
        var request = new { type = "Compra", ticker = "PETR4", quantity = 100m,
                            grossAmount = 1_000.00m, costs = 4.90m, date = "2026-01-02" };

        var response = await _client.PostAsJsonAsync("/api/operations", request);

        response.StatusCode.Should().Be(HttpStatusCode.Created);
    }

    [Fact]
    public async Task PostOperation_FutureDate_Returns422()
    {
        // RN-xx — data não pode ser futura → regra violada = 422 (não 500)
        var request = new { type = "Compra", ticker = "PETR4", quantity = 1m,
                            grossAmount = 10.00m, costs = 0m, date = "2999-01-01" };

        var response = await _client.PostAsJsonAsync("/api/operations", request);

        response.StatusCode.Should().Be(HttpStatusCode.UnprocessableEntity);
    }

    [Fact]
    public async Task GetOperation_Unknown_Returns404()
    {
        var response = await _client.GetAsync($"/api/operations/{Guid.NewGuid()}");

        response.StatusCode.Should().Be(HttpStatusCode.NotFound);
    }
}
```

Mapa de status sugerido (alinhe ao plano de testes do projeto, se houver): payload inválido → **400**;
recurso inexistente → **404**; regra de negócio violada → **422**; dependência externa
indisponível → **degrada com fallback, nunca 500**.

## Trocar a porta externa real por um stub

Não bata no serviço externo (aqui, o provedor de cotações) em teste. Substitua a porta por um stub determinístico no
`ConfigureServices` da fábrica (ou numa fábrica derivada por cenário):

```csharp
services.RemoveAll<IQuoteProvider>();
services.AddSingleton<IQuoteProvider>(new StubQuoteProvider(price: new Money(20.00m)));
// para o caminho de fallback, um stub que lança QuoteUnavailableException
```

## Cuidados com paralelismo no xUnit

- O xUnit cria **uma instância nova da classe de teste por teste** — o construtor é
  o setup por-teste; não há estado mutável compartilhado por padrão.
- `IClassFixture<T>` compartilha contexto **caro e imutável** uma vez por classe;
  `ICollectionFixture<T>`, entre classes da mesma coleção.
- O xUnit roda coleções diferentes **em paralelo**. Se duas classes compartilham o
  mesmo banco mutável, coloque-as na **mesma coleção** (`[Collection("Api")]`) para
  serializar, ou dê um banco isolado a cada uma. Para `:memory:`, cada fábrica tem
  sua própria conexão → já isolado.
- Use `IAsyncLifetime` para setup/teardown assíncrono (criar schema, semear).
