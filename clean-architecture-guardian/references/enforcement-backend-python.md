# Provar a fronteira no backend Python

Mesma ideia do guia de C#: a fronteira de camada só fica **garantida** quando um
teste falha o build ao inverter a seta. Em Python a ferramenta é o
**import-linter** (`pip install import-linter`, CLI `lint-imports`): ele lê o grafo
de imports do pacote e confere contratos declarados no `pyproject.toml`.
Exemplo abaixo tirado de um backend FastAPI real (import-linter 2.15, set/2026).

## Os três tipos de contrato que resolvem quase tudo

| Tipo | Para quê |
|---|---|
| `forbidden` | "este módulo nunca importa aquele" — domínio puro, router sem infraestrutura |
| `layers` | a ordem das camadas: cada uma só importa as de baixo |
| `independence` | módulos irmãos que não se conhecem (ex.: dois contextos) |

```toml
[tool.importlinter]
root_package = "app"
include_external_packages = true   # necessário para proibir fastapi/sqlalchemy

[[tool.importlinter.contracts]]
id = "dominio-puro"
name = "domain nao conhece framework, banco, HTTP nem as outras camadas"
type = "forbidden"
source_modules = ["app.domain"]
forbidden_modules = ["fastapi", "starlette", "sqlalchemy", "httpx",
                     "app.routers", "app.services", "app.infrastructure", "app.models"]

[[tool.importlinter.contracts]]
id = "camadas"
name = "routers -> services -> infrastructure -> domain"
type = "layers"
layers = ["app.routers", "app.services", "app.infrastructure", "app.domain"]
ignore_imports = [
    # Dívida conhecida: cada item com a demanda que vai quitá-la.
    "app.infrastructure.fila_ia -> app.services.tarefas_ativas",
]
```

## Adotar num código que já tem dívida

1. Escreva os contratos que o código **deveria** cumprir e rode `lint-imports`.
2. Cada violação vira uma linha em `ignore_imports`, **com comentário dizendo quando
   sai**. Assim o contrato vale a partir de hoje: import novo na direção errada
   quebra o build, e a dívida antiga fica listada em vez de escondida.
3. Rode no CI (`lint-imports --no-cache`) e, se quiser o mesmo portão no `pytest`,
   um teste que chama o CLI e exige saída 0.

## Armadilhas medidas

- **Sem `include_external_packages = true`** o contrato que proíbe `fastapi` ou
  `sqlalchemy` passa sempre: o pacote externo nem entra no grafo.
- **`allow_indirect_imports = true`** em `forbidden` quando só o import **direto**
  importa (router → service → infraestrutura é legítimo; router → infraestrutura não).
- **Import dentro de função conta.** O import-linter lê o AST inteiro: mover o import
  para dentro da função não esconde a dependência (e não deveria).
- **Windows:** redirecionar a saída para `NUL` faz o comando sair com 1 mesmo com
  todos os contratos KEPT (a impressão colorida falha no cp1252). Rode com
  `PYTHONUTF8=1` ou grave a saída num arquivo.

Fonte: documentação do import-linter (import-linter.readthedocs.io), contratos
`forbidden`, `layers` e `independence`.
