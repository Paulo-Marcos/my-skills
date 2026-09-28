# Referências

## Fonte norteadora (ler antes de tudo)
- Fabio Akita — **Boas práticas de projetos open source com LLM — o mínimo**
  - PT: https://akitaonrails.com/2026/05/30/boas-praticas-projetos-codigo-aberto-llm-o-minimo/
  - EN: https://akitaonrails.com/en/2026/05/30/open-source-best-practices-llm-the-minimum/

## Repositórios-modelo do autor (padrão concreto de CI/release/deploy)
- **ai-memory** — https://github.com/akitaonrails/ai-memory
  (referência canônica do `release.yml` build-once-reuse, `CHANGELOG.md`, `docs/install.md`)
- ai-jail, ai-usagebar, ghpending — toolkit citado em
  https://akitaonrails.com/en/2026/05/24/akita-ai-tips-toolkit-ai-jail-ai-memory-ai-usagebar/
- Família **Frank**: FBI, Mega, Yomik, Sherlock, Investigator (vibe-coded com Claude Code/Codex)
- openakita/openakita — https://github.com/openakita/openakita
- akitaonrails/llm-coding-benchmark — https://github.com/akitaonrails/llm-coding-benchmark

## Ferramentas de empacotamento e deploy
- **nfpm** (RPM/DEB a partir de um yaml) — https://github.com/goreleaser/nfpm
- **cross** (cross-compilation Rust) — https://github.com/cross-rs/cross
- **mise** (gerenciador de versões / instalação) — https://github.com/jdx/mise
- **Gitea** (registry Docker privado) — https://github.com/go-gitea/gitea
- **crates.io** (registro Rust) — https://crates.io

## Padrões e formatos
- **Keep a Changelog** — https://keepachangelog.com/
- **AGENTS.md** — https://agents.md/ · spec 2026: https://www.morphllm.com/agents-md-guide
- **llms.txt** — https://llmstxt.org/
- Notas sobre arquivos de regra/instrução para agentes —
  https://gist.github.com/0xdevalias/f40bc5a6f84c4c5ad862e314894b2fa6
