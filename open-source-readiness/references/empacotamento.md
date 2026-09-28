# Empacotamento e distribuição (Pilar 1, profundo)

> Leia quando o usuário for **distribuir binários** por múltiplos caminhos. Para a
> maioria dos projetos, "um caminho de instalação testável" já cumpre o mínimo — não
> empurre tudo isto de uma vez.

## Princípio central: compile uma vez, reempacote várias (build-once-reuse)

O erro comum é recompilar o binário dentro de cada formato (uma vez no Docker, outra no
pacote, outra no tarball). O padrão correto, usado nos releases do Akita (`ai-memory`):

1. **Compile o binário uma única vez por arquitetura** (job `binary`/`macos`/`windows`).
2. Suba os binários como **artifacts** do CI.
3. Todos os formatos seguintes **reusam** esses artifacts em vez de recompilar.
   Citação do `release.yml` do ai-memory: *"Docker images reuse the native Linux
   release artifacts instead of recompiling in Docker."*

Isso deixa o release rápido, determinístico e barato. Cross-compilation para várias
arquiteturas: [cross](https://github.com/cross-rs/cross) (Rust) ou toolchains nativas.

## Jobs de um release.yml maduro (modelo ai-memory)

| Job | Função |
|---|---|
| `validate-version` | Confere que a tag Git bate com a versão do manifesto (Cargo.toml/package.json/.csproj) |
| `binary` / `macos` / `windows` | Compila binários nativos por arquitetura (build-once) |
| `check-secrets` | Valida credenciais (Docker registry, AUR) antes de tentar publicar |
| `docker-amd64` / `docker-arm64` | Monta imagens reusando os binários nativos |
| `docker-manifest` | Publica manifest multi-arch e testa |
| `github-release` | Cria o release no GitHub com **checksums SHA256** |
| `aur` | Publica no Arch User Repository (em container Arch, via `makepkg`) |

Adapte: nem todo projeto precisa de todos os jobs. Comece por `binary` + `github-release`.

## Formatos por plataforma

### Linux
- **Tarball** (`.tar.gz`) com binário + hooks/templates + docs. O caminho universal.
- **RPM/DEB** via [nfpm](https://github.com/goreleaser/nfpm): um único `nfpm.yaml`
  descreve o pacote e gera ambos os formatos a partir do binário já compilado.
- **AUR** (Arch): um `PKGBUILD` publicado no Arch User Repository.
- **AppImage**: binário portátil único, roda sem instalação.

### macOS
- **Binários universais** (arm64 + x86_64), idealmente com **assinatura e notarização**
  (exige conta paga de desenvolvedor Apple). Sem notarização, o usuário precisa liberar
  manualmente no Gatekeeper — documente isso.

### Windows
- **Binário simples** (`.zip` com o `.exe`). Assinatura paga geralmente não vale a pena
  para projeto open source pequeno; documente o aviso do SmartScreen.

### Gerenciadores de pacote / ecossistema
- **Homebrew**: mantenha um **tap próprio** (`usuario/homebrew-tap`) com a fórmula
  apontando para os artifacts do release. Caminho mais limpo que o homebrew-core para
  começar.
- **Rust**: publique em [crates.io](https://crates.io) (`cargo publish`).
- **Node**: `npm publish`. **Python**: PyPI. **.NET**: NuGet / `dotnet tool`.
- **mise** ([jdx/mise](https://github.com/jdx/mise)): permite instalar via gerenciador
  de versões; útil para ferramentas de linha de comando.

## Meta de UX de instalação

O objetivo é **reduzir o atrito a quase zero**: idealmente um comando que o novo usuário
copia, cola e funciona. Liste os caminhos no topo do README, do mais simples ao mais
manual, e mantenha um `docs/install.md` se houver muitos.
