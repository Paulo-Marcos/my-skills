# Idempotência e escrita — não re-propor, não duplicar, não re-incomodar

A skill tem de poder rodar muitas vezes sem virar uma máquina de repetir as mesmas
sugestões. Três mecanismos garantem isso: **dedup multi-destino**, **ledger de
decisões** e **escrita marcada**. O modelo de operação por candidato é o do mem0:
classifique cada um como `ADD` / `UPDATE` / `SKIP` / `FLAG`.

## Classificação por candidato

Para cada convenção que passou na rubrica, procure um equivalente nos destinos e
decida a operação:

- **`ADD`** — não existe em lar nenhum. Proponha a inclusão.
- **`UPDATE`** — existe uma versão pior, parcial ou desatualizada. Proponha
  substituir/ampliar, mostrando o diff sobre o texto atual (não um ADD cego).
- **`SKIP`** — já existe equivalente (mesmo que com outras palavras). Não proponha;
  no máximo mencione "já coberto em <arquivo>" se for útil.
- **`FLAG`** — conflita com algo já escrito. **Não grave**: traga o conflito ao
  usuário e deixe-o decidir. Conflitos silenciosos são resolvidos de forma
  arbitrária pelo agente depois — por isso explicite.

## Onde procurar (varredura de dedup)

Antes de propor, varra os lares relevantes ao tipo do candidato:

- `~/.claude/skills/skill-prompt-builder/SKILL.md` e
  `references/*.md` (ou onde a skill estiver instalada) — para DNA de brief.
- `<repo>/CLAUDE.md` do projeto atual — regra de projeto.
- `~/.claude/CLAUDE.md` (se existir) — preferência global.
- `ai-memory` via `memory_query` — `_rules/` e afins.

Compare por **significado**, não por string exata: "cite a fonte" e "toda regra
cita sua origem (RN-xx)" são o mesmo — `SKIP`.

## Ledger de decisões (memória de aceites e rejeições)

Mantenha um registro leve em
`~/.claude/skills/convention-harvester/state/decisions-ledger.json` (ou a pasta
`state/` ao lado deste SKILL.md, onde a skill estiver instalada)
(crie a pasta `state/` na primeira escrita). Cada entrada:

```json
{
  "slug": "diff-antes-de-gravar-config",
  "norm_hash": "<hash do texto normalizado da regra>",
  "destination": "~/.claude/CLAUDE.md",
  "decision": "accepted",            // accepted | rejected
  "reason": "",                       // motivo, quando rejected
  "quote": "sempre me mostra o diff antes de salvar",
  "date": "AAAA-MM-DD"
}
```

Em toda execução, antes de mostrar a tabela, **filtre** os candidatos cujo
`norm_hash` já esteja no ledger:

- `accepted` → já vive no destino; é `SKIP` (a própria varredura também pegaria).
- `rejected` → o usuário já disse não; **não re-proponha** (modelo anti-nag do
  Renovate). Só reapresente se o usuário pedir explicitamente para reconsiderar.

> A skill não tem acesso a `Date.now()` em alguns contextos; pegue a data de hoje
> do ambiente (system prompt) ao gravar `date`, ou deixe o campo vazio se indisponível.

## Escrita: integre limpo, evite poluir

Arquivos como CLAUDE.md são lidos por humanos — não os encha de marcadores. Duas
estratégias:

1. **Integração natural (preferida para CLAUDE.md / SKILL.md):** insira a regra na
   seção certa, na voz do arquivo, como se sempre tivesse estado lá. A idempotência
   vem do ledger + da varredura de dedup, não de marcadores visíveis.
2. **Bloco gerenciado (opcional, para regiões que a skill controla):** se quiser
   uma área claramente "colhida", delimite com marcadores e, em re-execuções,
   substitua só o conteúdo interno:
   ```
   <!-- convention-harvester:BEGIN -->
   - <regras colhidas>
   <!-- convention-harvester:END -->
   ```
   Use isto apenas onde o ruído de comentário for aceitável; nunca dentro de prosa.

## Princípio de reversibilidade

Tudo que a skill grava deve ser texto simples, fácil de auditar e apagar. Nada de
estado opaco, nada de escrita destrutiva sem o diff ter passado pela aprovação do
usuário. Se algo deu errado, o usuário tem de conseguir desfazer abrindo o arquivo.
