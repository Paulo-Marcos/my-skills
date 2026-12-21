# Catálogo de skills orquestráveis + critério de classificação

Este arquivo define **quais** skills o `project-diagnostic` pode orquestrar e **com que
ângulo** cada uma avalia o projeto. Leia-o antes de montar o plano da Fase 1.

## Critério: o que entra e o que não entra

Entra a skill que **avalia / audita / revisa** algo do projeto **sem produzir artefato**
(read-only). Não entra a skill que **faz o trabalho de uma etapa** (escreve/implementa/
refatora/gera código ou testes), porque "avaliar o projeto" não é o papel dela.

| Sinal na `description` da skill | Classe | No diagnóstico? |
|---|---|---|
| "audita", "revisa", "mapeia", "analisa", "diagnostica", "aponta", "critica" | avaliativa | **Sim** |
| "implementa", "escreve", "gera código/testes", "refatora", "scaffold", "cria migration" | produção | **Não** (bloqueio) |
| produz artefato (commit, ADR, código) mas pode ser **redirecionada** para avaliar | híbrida | **Sim, em ângulo diagnóstico** (ver abaixo) |

### Lista de bloqueio (nunca orquestrar)
`ddd-implementation`, `csharp-craft`, `tdd-dotnet`, `tdd-react`, `ef-core-data-architect`,
`react-frontend-engineer`, `ux-usability`, qualquer skill do **plugin Expo**. Também o
próprio `project-diagnostic` (não se auto-orquestra) e skills de pura formatação/saída
(família `caveman*`).

> A classificação é por `description`, não por nome decorado. Se aparecer uma skill nova,
> aplique a tabela acima; na dúvida, proponha como "sugerida (confirmar)" no gate, nunca no
> núcleo fixo.

## Núcleo fixo — sempre proposto, com ângulo de avaliação

Cada skill abaixo roda para **avaliar o projeto**, não para entregar seu artefato normal.

| Skill | Lente | Ângulo de avaliação (o que o subagente deve responder) |
|---|---|---|
| `skill-router` | Ativação de skills | A configuração de skills cobre os escopos do projeto? Há lacuna/gatilho fraco/sobreposto/largo demais? (Modo AUDITAR, sem aplicar diffs.) |
| `clean-architecture-guardian` | Arquitetura/SOLID | As camadas e a direção de dependência estão respeitadas? Há violação de camada, acoplamento, SRP/OCP/LSP/ISP/DIP, padrão mal aplicado ou overengineering? |
| `clean-code-review` | Legibilidade (micro) | Onde a legibilidade dói? Nomes, tamanho de função, aninhamento, duplicação, código morto, comentário inútil — com a fonte (capítulo/refactoring). |
| `open-source-readiness` | Prontidão p/ GitHub | O repo atende ao mínimo (superfície de instalação, CI com testes, README/CHANGELOG/deploy, AGENTS.md/llms.txt)? O que falta? (Só **auditar**, não andaimar arquivos.) |
| `proposal-architect` | Stack/arquitetura | **Pelo contexto atual do projeto**, a stack/arquitetura/design escolhidos continuam adequados? Há lacuna de ADR, decisão não registrada, ou risco de over/under-engineering? (Avaliar o existente — **não** escrever um ADR novo.) |
| `conventional-commit-gitmoji` | Histórico de commits | O histórico recente segue o padrão (Conventional Commits + gitmoji, imperativo no idioma do repo, um commit por funcionalidade, rodapé/citação RN-xx/D-xxx)? Onde desvia? (Avaliar `git log` — **não** criar commit.) |

### Como redirecionar as híbridas para avaliação
- **`proposal-architect`** normalmente gera um ADR. No diagnóstico, peça-lhe para **julgar o
  que já existe**: confronte a stack/arquitetura real (ver `CLAUDE.md`, `docs/adr/`, estrutura
  de pastas, manifestos) com a proposta do projeto e aponte desalinhamentos, decisões não
  documentadas e riscos. Saída = achados, não um ADR novo.
- **`conventional-commit-gitmoji`** normalmente escreve uma mensagem. No diagnóstico, peça-lhe
  para **auditar o histórico** (`git log --oneline -n 50` e mensagens completas de amostra)
  contra o padrão do repo e listar desvios. Saída = achados, não um commit.

## Auto-detectadas (sugerir, nunca forçar)
Transversais que **podem** ajudar dependendo do projeto; entram só com "ok" do usuário:
- `convention-harvester` — há orientações de processo recorrentes no histórico que deveriam
  virar convenção/regra registrada?
- `delivery-report` — o projeto tem um padrão de fechamento/entrega; está sendo seguido?

Outras que surgirem no inventário e casarem com o critério avaliativo: apresente como
sugestão com uma linha de justificativa.
