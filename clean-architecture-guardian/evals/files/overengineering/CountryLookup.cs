namespace MyApp.Reference;

// Tabela de referência simples: código do país -> nome.
// Abaixo, a "solução" que foi entregue para isso.

public interface IRepository<T>
{
    T GetById(int id);
    IEnumerable<T> GetAll();
    void Add(T entity);
    void Update(T entity);
    void Delete(int id);
    IEnumerable<T> Query(Func<T, bool> predicate);
}

public interface ICountryResolverStrategy
{
    string Resolve(string code);
}

public class DefaultCountryResolverStrategy : ICountryResolverStrategy
{
    private readonly IRepository<Country> _repo;
    public DefaultCountryResolverStrategy(IRepository<Country> repo) => _repo = repo;
    public string Resolve(string code) =>
        _repo.Query(c => c.Code == code).FirstOrDefault()?.Name ?? "Unknown";
}

public interface ICountryResolverFactory
{
    ICountryResolverStrategy Create();
}

public class CountryResolverFactory : ICountryResolverFactory
{
    private readonly IRepository<Country> _repo;
    public CountryResolverFactory(IRepository<Country> repo) => _repo = repo;
    public ICountryResolverStrategy Create() => new DefaultCountryResolverStrategy(_repo);
}

public class Country
{
    public int Id { get; set; }
    public string Code { get; set; } = "";
    public string Name { get; set; } = "";
}

// Uso:
//   var strategy = _factory.Create();
//   var name = strategy.Resolve("BR");
