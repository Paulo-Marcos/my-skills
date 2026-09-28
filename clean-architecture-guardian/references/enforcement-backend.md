# Provar a fronteira no backend C#/.NET

Eyeballing pega muita coisa, mas a fronteira de camada só fica **garantida** com
um teste de arquitetura que falha o build quando a seta é invertida. Use isto
para transformar um achado de direção de dependência (🔴) numa rede de proteção
permanente. Status das ferramentas confirmado em 2025/2026.

## Escolha da ferramenta

| Ferramenta | Use quando | Status (2025/2026) |
|---|---|---|
| **NetArchTest.eNhancedEdition** | Regras de direção/nomenclatura via API fluente, leve, dentro do xUnit | Ativo (v1.4.x). Fork mantido do `NetArchTest.Rules`, que está **congelado em v1.3.2 (2021)** — não use o original |
| **TngTech.ArchUnitNET** | Regras mais ricas (DSL de camadas, slices, condições custom) | Ativo (v0.13.x, 2026). Mais expressivo, porém mais pesado |
| **SonarAnalyzer.CSharp** + analyzers .NET | Smells de código em tempo de compilação (complexidade, params demais, dead code) | Ativo. **Complementar**, não substitui teste de arquitetura |

Recomendação para um Clean Architecture de solução única: **ArchUnitNET** (regras
ricas) **ou** **NetArchTest.eNhancedEdition** (fluente e leve) para *direção*,
**+ SonarAnalyzer.CSharp** para *smells*. Analyzers veem um projeto por vez e
**não** enxergam arquitetura entre assemblies — por isso a direção precisa do
teste, não só do analyzer.

## Teste mínimo — "Domain não pode depender de Infrastructure/EF/ASP.NET"

**NetArchTest.eNhancedEdition** (pacote `NetArchTest.eNhancedEdition`):
```csharp
[Fact]
public void Domain_nao_depende_de_infra_nem_frameworks() {
    var result = Types.InAssembly(typeof(Money).Assembly)   // qualquer tipo do Domain
        .ShouldNot()
        .HaveDependencyOnAny(
            "MyApp.Infrastructure",
            "Microsoft.EntityFrameworkCore",
            "Microsoft.AspNetCore")
        .GetResult();

    result.IsSuccessful.Should().BeTrue(
        because: string.Join(", ", result.FailingTypeNames ?? Array.Empty<string>()));
}
```

**ArchUnitNET** (pacotes `TngTech.ArchUnitNET` + `TngTech.ArchUnitNET.xUnit`):
```csharp
private static readonly Architecture Arch = new ArchLoader()
    .LoadAssemblies(typeof(Money).Assembly, typeof(AppDbContext).Assembly).Build();

[Fact]
public void Domain_nao_depende_de_infra() {
    IArchRule rule = Types().That().ResideInNamespace("MyApp.Domain")
        .Should().NotDependOnAny(Types().That().ResideInNamespace("MyApp.Infrastructure"))
        .Because("Clean Architecture: o domínio só aponta para dentro");
    rule.Check(Arch);
}
```

Outras regras úteis (mesma API): Application não depende de Api/Presentation;
controllers não dependem de DbContext direto; tipos de Domain são `sealed`/sem
setter público quando for invariante; nada de namespace `*.Infrastructure` dentro
de `*.Domain`.

## Gotchas (avise o usuário)

- **Match por string de namespace, não por referência de assembly.** Um typo ou
  namespace renomeado faz a regra passar em falso (falso verde). Cubra com pelo
  menos uma regra que também valide *o que deve* depender, não só o que não deve.
- **NetArchTest enxerga só dependências compiladas no IL** — um tipo usado de
  forma que some na compilação pode não aparecer.
- **ArchUnitNET: rode em Debug.** Otimizações de Release (inlining, reescrita de
  async/closures) alteram o IL e podem fazer a regra perder/relatar errado.
- **eNhancedEdition não é 100% retrocompatível** com o `NetArchTest.Rules` 1.3.2:
  trocar o pacote pode quebrar regras existentes.
- **Analyzers precisam de tuning** via `.editorconfig` (severidade) ou o ruído
  afoga o sinal real. Use `Microsoft.CodeAnalysis.BannedApiAnalyzers` com um
  `BannedSymbols.txt` para barrar namespaces específicos em código de domínio.

## Onde colocar

Um projeto de teste dedicado, ex.: `tests/Architecture.Tests`, rodando no CI
junto dos testes unitários. Falha de arquitetura deve quebrar o build — é o que
torna a fronteira real em vez de aspiracional.

Fontes: NetArchTest.eNhancedEdition (NeVeSpl/NetArchTest.eNhancedEdition),
ArchUnitNET (TNG/ArchUnitNET, archunitnet.readthedocs.io), SonarAnalyzer.CSharp,
Roslyn analyzers (learn.microsoft.com), Milan Jovanović — architecture testing.
