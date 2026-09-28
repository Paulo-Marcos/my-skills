# Performance de código (núcleo)

> A espinha: **correção → clareza → medir → otimizar o gargalo nomeado.** O default
> honesto, inclusive num MVP (single-user, SQLite, dados modestos), é **código claro
> que aloca**. As ferramentas avançadas abaixo são a *exceção que um benchmark ou
> profiler justifica* — pular direto para elas sem um número é o anti-padrão.

**Escopo:** performance de **código em memória**. Performance de **consulta EF**
(N+1, `AsNoTracking`, projeção, split query, keyset) é da **ef-core-data-architect**
— não a duplique aqui; se o gargalo é a query, faça o hand-off.

## Cheat sheet: aplicar por default × só sob medição

| Área | Aplique por default | Só com profiler/benchmark |
|---|---|---|
| async | async-all-the-way, sem `async void`, sem `.Result`, propague `CancellationToken` | `ValueTask`, `TaskCompletionSource` manual |
| memória | código claro que aloca; `StringBuilder` em loop | `Span`/`stackalloc`/`ArrayPool`, structs tunados |
| LINQ (memória) | LINQ legível; materialize uma vez se reenumerar | loop explícito em hot path |
| coleções | `List`, `Dictionary`/`HashSet` p/ lookup | `Frozen*` p/ build-once/read-many |
| sempre | correção e clareza primeiro | BenchmarkDotNet + profiler antes de qualquer um acima |

---

## 1. async/await correto

Estas são **baseline de correção**, não otimização — async errado trava ou derruba
o processo, então não espere benchmark para arrumá-las.

- **Nunca `async void`** (exceto event handler de UI). Não dá para `await`, e exceção
  não capturada **derruba o processo**. Retorne `Task`.
- **Não bloqueie em async**: nada de `.Result`, `.Wait()`, `.GetAwaiter().GetResult()`
  numa `Task` que você poderia `await`. Em contexto capturado isso **deadlocka**; no
  thread pool, causa starvation. *Sync-over-async é pior que uma API síncrona de
  verdade* (Fowler). Vá async de ponta a ponta.
- **Propague `CancellationToken`** em todo método de I/O e honre-o em loops longos.
- **`ConfigureAwait(false)` em código de biblioteca** (sem contexto de UI/request para
  retomar). Em código de app ASP.NET Core é no-op — não espalhe.
- **`IAsyncEnumerable<T>` + `await foreach`** para streamar páginas/resultados grandes
  sem materializar uma `List` inteira.

```csharp
public async Task<IReadOnlyList<Trade>> GetAsync(CancellationToken ct)
{
    // await direto; sem .Result; ct flui adiante
    var quotes = await _quotes.FetchAsync(ct);
    return quotes.Select(Map).ToList();
}
```

**`ValueTask` (regra do Stephen Toub):** default é `Task` (mais difícil de usar
errado). Use `ValueTask<T>` **só** quando (a) o método é quente, (b) ele *frequente-
mente completa de forma síncrona* (cache/buffer), e (c) o profiler mostra que a
alocação da `Task` importa. Nunca `await` duas vezes, nunca concorrente.

```csharp
public ValueTask<User> GetAsync(int id) =>
    _cache.TryGetValue(id, out var u) ? new(u) : new(LoadFromDbAsync(id));
```

**Over-engineering:** `ValueTask` em método que quase sempre vai async (uma chamada
de DB de tiro único) não ganha nada e adiciona armadilha. `ConfigureAwait(false)` em
controller. `TaskCompletionSource` manual onde `async`/`await` resolve.

Fonte: [AsyncGuidance (davidfowl)](https://github.com/davidfowl/AspNetCoreDiagnosticScenarios/blob/master/AsyncGuidance.md) ·
[ValueTask whys/whats/whens (Toub)](https://devblogs.microsoft.com/dotnet/understanding-the-whys-whats-and-whens-of-valuetask/).

---

## 2. Alocação & memória

Estas são **otimização** — só entram depois que um benchmark aponta a alocação.

- **`Span<T>`/`ReadOnlySpan<T>`** para fatiar/parsear sem cópia, síncrono. *Não* pode
  ser campo de classe nem cruzar `await`; nesses casos use `Memory<T>`.
- **`stackalloc`** para buffer pequeno, fixo e curto (**< ~1 KB**; a stack tem
  ~1 MB/512 KB — estourar é crash não-capturável). Acima disso, `ArrayPool`.
- **`ArrayPool<T>.Shared`** para reaproveitar buffers grandes/transitórios e poupar o
  LOH — **sempre devolva em `try/finally`** e nunca use o buffer após devolver.
- **struct vs class:** struct para valor *pequeno* (≈≤16–24 bytes), imutável, sem
  identidade; marque `readonly struct` (o compilador pula cópias defensivas). Struct
  grande: passe por `in`/`ref`.
- **Evite boxing:** não armazene/retorne value type como `object` ou via interface
  não-genérica em hot path; prefira genéricos.
- **`StringBuilder`** ao concatenar em loop ou número desconhecido de pedaços. Para um
  conjunto fixo e conhecido, `+`/interpolação/`string.Join` é mais claro e suficiente.

```csharp
// Span: parse sem Substring (zero alocação) — justificável só em caminho quente medido
ReadOnlySpan<char> s = "PETR4".AsSpan();
var letters = s[..4]; var digits = s[4..];
```

**Over-engineering (a fronteira que mais importa):** `Span`/`stackalloc`/`ArrayPool`
são *ferramentas de hot path*. Em controller CRUD, app service, handler de request —
que rodam uma fração ínfima do que o GC liga — usá-los troca legibilidade e segurança
(bug de lifetime, risco de overflow) por alocações que o GC recupera de graça.
Transformar um concat de 3 linhas em `StringBuilder`, ou um `record` num
`readonly ref struct` à mão, é prematuro. **Default = código claro que aloca; tooling
de micro-alocação é a exceção que você justifica com números.**

Fonte: [Memory e span (MS)](https://learn.microsoft.com/en-us/dotnet/standard/memory-and-spans/) ·
[Span — Adam Sitnik](https://adamsitnik.com/Span/) ·
[concatenação de string (MS)](https://learn.microsoft.com/en-us/troubleshoot/developer/visualstudio/csharp/language-compilers/string-concatenation).

---

## 3. LINQ (em memória / LINQ-to-objects)

- **Execução adiada:** uma cadeia LINQ sobre `IEnumerable<T>` é uma *descrição*, não o
  resultado — roda a cada enumeração.
- **Enumeração múltipla é o bug #1:** iterar a mesma query duas vezes reexecuta o
  pipeline inteiro (e re-bate na fonte). **Materialize uma vez** com `.ToList()`/
  `.ToArray()` quando for enumerar mais de uma vez ou a fonte for cara.
- **Hot path:** LINQ aloca (closures, iterador, delegates). Em loop interno apertado,
  `for`/`foreach` é mensuravelmente mais enxuto.

```csharp
var list = source.Where(Expensive).ToList(); // materializa 1x
var count = list.Count;  var first = list[0]; // reusa sem reexecutar o Where
```

**Over-engineering:** reescrever LINQ legível em loop manual *no geral* por
"performance" é otimização prematura clássica — para código que roda esporadicamente
sobre coleções pequenas, a alocação é irrelevante e você perdeu clareza. Caia para
loop **só** em hot path comprovado. E não `.ToList()` defensivamente em tudo: isso
força execução imediata e mais uma alocação — materialize *porque* você reenumera ou
precisa de um snapshot, não por reflexo.

> **Cuidado com o limite `IQueryable` → `IEnumerable`:** num contexto EF, chamar
> `.AsEnumerable()`/`.ToList()` cedo demais puxa tudo para a memória e avalia
> `Where`/`Select` posteriores no cliente. Manter o filtro dentro do `IQueryable` (p/
> virar SQL) é assunto de **ef-core-data-architect** — aqui fica só o alerta.

Fonte: [execução adiada (MS)](https://learn.microsoft.com/en-us/dotnet/standard/linq/deferred-execution-lazy-evaluation).

---

## 4. Coleções

- **`List<T>`/array** — sequência ordenada e indexada, default. Array (ou `List` com
  capacidade) quando o tamanho é conhecido.
- **`Dictionary`/`HashSet`** para lookup/pertencimento O(1) em vez de `List.Contains`
  O(n) dentro de loop.
- **`FrozenDictionary`/`FrozenSet` (.NET 8+)** para tabela **construída uma vez e lida
  muitas** (mapas de config, rotas estáticas): criação mais cara, leitura ~50% mais
  rápida, imutável ⇒ thread-safe.

**Over-engineering:** `Frozen*` para coleção que muda, ou lida poucas vezes — o custo
de "congelar" nunca se paga; use `Dictionary`/`HashSet`. `Immutable*` (árvore AVL) lê
*mais devagar* que o mutável — escolha por semântica de cópia, não por velocidade. E
não passe de `List<T>` para uma coleção de 10 itens iterada linearmente.

Fonte: [Frozen collections (okyrylchuk)](https://okyrylchuk.dev/blog/when-to-use-frozen-collections-in-dotnet/).

---

## 5. Disciplina de medição

- **Meça antes de otimizar.** Otimização é resposta *dirigida ao que o profiler
  revela* — colete dado, não anedota. Não adivinhe o hot path.
- **`BenchmarkDotNet`** é o padrão para microbenchmark: sempre **Release**, fora do
  debugger; deixe-o cuidar de warmup/iterações/estatística. `[MemoryDiagnoser]` para
  ver alocação, não só tempo.
- **Uma mudança por vez**, com antes/depois guardado. Profiler (VS Profiler, PerfView,
  dotnet-trace) para *achar* o hotspot; BenchmarkDotNet para *medir* o candidato.

> **A regra que governa esta página inteira:** toda otimização das seções 1–4
> (exceto a correção de async) precisa de uma medição que a justifique. Saltar para
> `Span`/`ValueTask`/`Frozen*` sem um número *é* o anti-padrão. Ordem inegociável:
> **correção → clareza → medir → otimizar o gargalo nomeado.**

Fonte: [BenchmarkDotNet good practices](https://benchmarkdotnet.org/articles/guides/good-practices.html).
