# Gitmoji — tabela de referência

Fonte: https://gitmoji.dev. Use esta lista quando o subset da SKILL.md não cobrir a
intenção. **Regra:** o **tipo** Conventional manda; o emoji só refina a leitura.
Continue usando um tipo Conventional válido — o emoji específico é decoração semântica.

## Mapa intenção → emoji (os mais usados)

| Intenção | Emoji | Shortcode | Tipo Conventional sugerido |
|---|---|---|---|
| Nova funcionalidade | ✨ | `:sparkles:` | `feat` |
| Corrigir bug | 🐛 | `:bug:` | `fix` |
| Hotfix crítico | 🚑️ | `:ambulance:` | `fix` |
| Documentação | 📝 | `:memo:` | `docs` |
| Refatorar código | ♻️ | `:recycle:` | `refactor` |
| Testes (add/ajusta/passa) | ✅ | `:white_check_mark:` | `test` |
| Teste que falha (TDD red) | 🧪 | `:test_tube:` | `test` |
| Performance | ⚡️ | `:zap:` | `perf` |
| Estrutura/formato do código | 🎨 | `:art:` | `style` |
| UI / arquivos de estilo | 💄 | `:lipstick:` | `feat`/`style` |
| Config | 🔧 | `:wrench:` | `chore` |
| Scripts de desenvolvimento | 🔨 | `:hammer:` | `chore` |
| Empacotar / build | 📦️ | `:package:` | `build` |
| CI: corrigir build | 💚 | `:green_heart:` | `ci` |
| CI: adicionar/atualizar pipeline | 👷 | `:construction_worker:` | `ci` |
| Subir dependências | ⬆️ | `:arrow_up:` | `chore`/`build` |
| Baixar dependências | ⬇️ | `:arrow_down:` | `chore`/`build` |
| Adicionar dependência | ➕ | `:heavy_plus_sign:` | `chore`/`build` |
| Remover dependência | ➖ | `:heavy_minus_sign:` | `chore`/`build` |
| Remover código/arquivos | 🔥 | `:fire:` | `refactor`/`chore` |
| Remover código morto | ⚰️ | `:coffin:` | `refactor` |
| Trabalho em progresso (evite no main) | 🚧 | `:construction:` | `chore` |
| Segurança/privacidade | 🔒️ | `:lock:` | `fix` |
| Reverter mudanças | ⏪️ | `:rewind:` | `revert` |
| Configuração inicial / scaffold | 🎉 | `:tada:` | `chore`/`feat` |
| Merge de branches | 🔀 | `:twisted_rightwards_arrows:` | `chore` |

## Notas
- Emoji unicode (✨) vs shortcode (`:sparkles:`): este projeto usa **unicode** no
  assunto (renderiza em qualquer cliente git). O shortcode só renderiza no GitHub e em
  ferramentas que o convertem — fica aqui como referência.
- **Um emoji só** por commit. Emoji duplicado ou múltiplo é erro de formatação.
</content>
