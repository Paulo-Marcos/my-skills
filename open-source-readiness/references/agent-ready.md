# Repositório legível por agentes — AGENTS.md e llms.txt

> Complemento ao artigo de Akita (estado da arte de 2026). O artigo defende
> **padronização para automação confiável por LLM**; `AGENTS.md` e `llms.txt` são os
> formatos que materializam isso. Proponha-os ao usuário — não imponha.

## AGENTS.md — o "README para agentes"

Formato aberto ([agents.md](https://agents.md/),
[spec 2026](https://www.morphllm.com/agents-md-guide)). É Markdown comum; o agente
simplesmente lê o texto. Complementa o README humano com o contexto operacional que
poluiria o README ou que o agente não deveria adivinhar.

**Regra de ouro:** cada linha deve conter algo que o agente **não** consegue inferir
lendo o código, o manifesto de dependências ou a doc existente. Um `AGENTS.md`
auto-gerado cheio de redundância **atrapalha** em vez de ajudar.

Seções típicas (use só as que agregam):
- **Project overview** — o que é, em uma frase.
- **Setup / Build / Test** — comandos exatos para preparar, compilar e testar.
- **Code style / Conventions** — convenções não óbvias.
- **PR / Commit instructions** — formato de título, checks obrigatórios antes do commit.
- **Security gotchas** — armadilhas (ex.: "nunca comite `config/deploy.env`").

Template inicial em [../assets/AGENTS.md](../assets/AGENTS.md).

### Relação com CLAUDE.md / .cursorrules

`AGENTS.md` é o formato neutro de fornecedor. Ferramentas específicas (Claude Code →
`CLAUDE.md`, Cursor → `.cursorrules`) têm seus próprios arquivos. Se o projeto já mantém
um `CLAUDE.md` rico, o `AGENTS.md` pode ser um resumo neutro que aponta para ele — evite
manter dois arquivos extensos que divergem. Confirme a estratégia com o usuário.

## llms.txt — mapa do projeto para LLMs

[llms.txt](https://llmstxt.org/) é um arquivo na raiz (ou `/llms.txt` do site) que dá a
um LLM um **mapa conciso** do conteúdo mais útil: breve descrição + links para os
markdowns detalhados (README, docs/, arquitetura). Faz mais sentido para projetos com
site/documentação publicada do que para um CLI pequeno — avalie o custo/benefício antes
de gerar.

Estrutura mínima:

```markdown
# Nome do projeto

> Uma frase: o problema que resolve.

## Docs
- [README](https://.../README.md): visão geral e instalação
- [Arquitetura](https://.../docs/ARCHITECTURE.md): decisões de design
- [Changelog](https://.../CHANGELOG.md): histórico de versões
```

## Por que isto fecha o ciclo do artigo

Akita argumenta que padronização permite ao agente "executar sem ambiguidade". Um
`bin/deploy` padronizado + um `AGENTS.md` honesto é exatamente isso: o repositório
passa a se explicar para a máquina, e o release/deploy/manutenção viram automação
confiável em vez de conhecimento tribal.
