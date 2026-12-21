# Portão hostil — onde olhar

Lista de verificação da Fase 2. Cada item é um lugar onde código pode rodar,
vazar ou afrouxar uma guarda sem aparecer como "lógica nova".

## Executa na instalação ou no teste

| Onde | O que procurar |
|---|---|
| `package.json` | `preinstall`, `install`, `postinstall`, `prepare`, `prepublish`: rodam no `npm ci` |
| `pyproject.toml` / `setup.py` / `setup.cfg` | `build-backend` incomum, `setup.py` com rede ou `os.system` |
| `conftest.py`, `pytest.ini`, plugins do pytest | código no import roda antes de qualquer teste |
| `vitest.config.*`, `vite.config.*` | `setupFiles`, plugins; rodam no `vitest run` |
| `.githooks/`, `.pre-commit-config.yaml` | hook novo ou alterado roda no próximo commit de quem clonar |
| `*.ps1`, `*.bat`, `*.cmd`, `*.vbs` | `Invoke-Expression`/`iex`, `DownloadString`, `Start-Process` com URL, `-EncodedCommand`, `Set-ExecutionPolicy`, `Add-MpPreference` (exclusão do Defender) |
| Scripts de bootstrap e de início do app | rodam na máquina do operador, com os dados reais |

## CI e release

- `on: pull_request_target` com checkout do head do PR → código do PR roda com segredos.
- `permissions:` ampliada (`contents: write`, `id-token: write`, `packages: write`).
- `${{ github.event.pull_request.title }}` (ou body, branch) interpolado dentro de `run:` → injeção de shell.
- Action por tag (`@v4`) ou branch em vez de SHA; action nova de dono desconhecido.
- Passo de release/deploy novo, ou `if:` que deixa de exigir tag.
- Artefato baixado de outro workflow sem conferir a origem.

## Dependências

- Pacote novo: confira o nome exato no registro oficial (PyPI, npm), o autor, a idade e o volume de download. Nome a uma letra de um famoso é typosquat até prova em contrário.
- `==x.y.z` que virou `>=x.y`: alarga o que o CI instala sem mudar código.
- Fonte `git+https://`, `file:`, caminho local ou índice extra (`--extra-index-url`).
- Lockfile (`package-lock.json`) mudado sem mudança correspondente no manifesto.
- Dependência que some e volta com outro nome.

## Guarda-corpo afrouxado

Cada item abaixo é uma decisão do dono do projeto. Num PR, é **[BLOQUEANTE]**
até ele confirmar:

- entrada nova em lista de exceções de catraca: as listas de exceção dos testes de tamanho de arquivo, de função e do pyright; `ignore_imports` do import-linter; `excludedFiles` do ESLint; `per-file-ignores` do ruff;
- teto de exceção **aumentado**;
- `# noqa`, `# type: ignore`, `eslint-disable`, `@ts-expect-error` novos sem motivo escrito;
- regra `deny` removida ou `allow` ampliado em `.claude/settings.json`;
- trava removida ou encolhida em `.guia/locks/registry.yaml`;
- teste apagado, marcado `skip`/`xfail`, ou com asserção enfraquecida;
- limite de CI relaxado (`continue-on-error: true`, `|| true`, gate trocado por aviso).

## Ofuscação e disfarce

- Controles bidirecionais Unicode (U+202A–U+202E, U+2066–U+2069) e caracteres de largura zero em código.
- Homóglifos em identificadores (cirílico `а` no lugar de `a`).
- String longa em base64/hex decodificada em tempo de execução.
- Arquivo minificado ou "gerado" sem o gerador no repositório.
- Binário novo (`git diff --numstat` mostra `-  -`).

Busca rápida no diff. Caracteres invisíveis com Python, que funciona igual no
PowerShell e no Git Bash (o `grep -P` falha no locale do Windows e a classe
Unicode no `Select-String` depende do encoding do console):

```powershell
git diff $BASE...$HEAD | python -c "import sys,re; t=sys.stdin.buffer.read().decode('utf-8','replace'); [print(i+1, repr(l[:120])) for i,l in enumerate(t.splitlines()) if re.search('[‪-‮⁦-⁩​-‍﻿]', l)]"
git diff $BASE...$HEAD | Select-String -Pattern 'iex|Invoke-Expression|DownloadString|EncodedCommand|base64|eval\(|exec\(|new Function|child_process|shell=True'
```

## Credenciais e dados do operador

Num app local, os ativos típicos são: o `.env`, os arquivos de token e de
cliente OAuth (`token.json`, `client_secrets.json`), os bancos de dados locais,
o perfil de navegador usado por automação (CDP) e a sessão das CLIs de IA
(assinatura ou chave). Levante os do projeto no `AGENTS.md` do base e na deny
list do agente. Código novo que lê, copia, envia ou registra em log qualquer um
deles precisa de motivo explícito no PR.
