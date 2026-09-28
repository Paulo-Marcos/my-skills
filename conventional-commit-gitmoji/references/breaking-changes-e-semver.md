# Breaking changes, footers e SemVer

Fonte: Conventional Commits v1.0.0 (https://www.conventionalcommits.org/en/v1.0.0/).

## Breaking change — duas formas (use as duas juntas para clareza)

1. **`!` antes dos dois-pontos** no assunto:
   ```
   ✨ feat(api)!: remove campo `precoMedioAntigo` da resposta de carteira
   ```
2. **Rodapé `BREAKING CHANGE:`** descrevendo a quebra:
   ```
   ✨ feat(api)!: altera contrato de /carteira

   BREAKING CHANGE: o campo `precoMedioAntigo` foi removido; use `precoMedio`.

   Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>
   ```

Regras:
- `BREAKING CHANGE` é **caixa alta** e sensível a maiúsculas. `BREAKING-CHANGE` é
  sinônimo aceito como token de rodapé.
- O `!` pode acompanhar qualquer tipo (`feat!`, `fix!`, `refactor!`…).

## Relação com SemVer
- `fix` → **PATCH** (x.y.**z**).
- `feat` → **MINOR** (x.**y**.0).
- Qualquer commit com `!`/`BREAKING CHANGE` → **MAJOR** (**x**.0.0), independente do tipo.

## Footers (rodapés)
- Vêm depois do corpo, separados por **uma linha em branco**.
- Token usa hífen no lugar de espaço: `Reviewed-by:`, `Refs:`, `Co-Authored-By:`.
- Exceção: `BREAKING CHANGE:` (com espaço) é permitido como token.
- Múltiplos rodapés, um por linha:
  ```
  Refs: #123
  Reviewed-by: Maria
  Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>
  ```

## No MVP deste projeto
Trabalho em `main`, repo novo, 1 dev. Breaking changes são raros agora, mas quando a
API/contrato mudar de forma incompatível, marque com `!` + `BREAKING CHANGE:` para que
o histórico já carregue a informação de versão.
</content>
