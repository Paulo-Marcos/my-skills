# Padrões de busca por stack

Cada padrão encontra **candidatos**. O achado só existe depois de seguir o
dado até ali (Fase 3) e tentar derrubá-lo (Fase 5). Use só as seções das
stacks presentes no projeto.

Com a ferramenta Grep (ripgrep), passe o padrão como regex. No terminal:
`rg -n --hidden -g '!node_modules' -g '!.venv' '<padrão>'`.

## Python

| Risco | Padrão |
|---|---|
| Comando por string | `shell=True`, `os\.system\(`, `os\.popen\(`, `subprocess\.[a-z_]+\(f?["']` |
| Execução dinâmica | `\beval\(`, `\bexec\(`, `compile\(`, `__import__\(`, `importlib\.import_module\(` |
| Desserialização insegura | `pickle\.loads?\(`, `yaml\.load\((?!.*SafeLoader)`, `marshal\.loads`, `shelve\.open` |
| SQL montado | `execute\(f["']`, `execute\([^)]*%`, `text\(f["']`, `\.format\(.*(SELECT|INSERT|UPDATE|DELETE)` |
| Caminho vindo de fora | `Path\([^)]*(request|nome|name|slug|user|arquivo|file)`, `os\.path\.join\([^)]*(request|nome)`, `open\([^)]*(request|nome)` |
| Arquivo compactado | `extractall\(`, `ZipFile\(`, `tarfile\.open\(` (travessia via `../` dentro do arquivo) |
| TLS desligado | `verify=False`, `ssl\._create_unverified_context`, `CERT_NONE` |
| Rede | `requests\.(get|post)\(`, `httpx\.`, `urllib\.request`, `socket\.` — conferir destino e timeout |
| Sem timeout | `subprocess\.(run|Popen|call)\((?![^)]*timeout)` |
| Segredo em log | `log(ger)?\.(info|debug|warning|error)\([^)]*(token|secret|senha|password|key)` |
| Bind aberto | `0\.0\.0\.0`, `host=["']0` |
| CORS aberto | `allow_origins=\[["']\*`, `allow_origin_regex` |

## TypeScript / React / Node

| Risco | Padrão |
|---|---|
| HTML de dado | `dangerouslySetInnerHTML`, `innerHTML\s*=`, `outerHTML`, `document\.write` |
| Execução dinâmica | `\beval\(`, `new Function\(`, `setTimeout\(["']`, `setInterval\(["']` |
| Processo (Node) | `child_process`, `exec\(`, `execSync\(`, `spawn\([^)]*shell:\s*true` |
| URL de usuário | `href=\{`, `src=\{`, `window\.open\(`, `location\.(href|assign)` — checar `javascript:` |
| Mensagens entre janelas | `addEventListener\(["']message` sem checar `event.origin`, `postMessage\([^)]*["']\*` |
| Armazenamento de segredo | `localStorage\.setItem\([^)]*(token|key|secret)` |
| Scripts de instalação | `"(pre|post)?install"`, `"prepare"` em `package.json` |

## PowerShell / Windows

| Risco | Padrão |
|---|---|
| Execução de string | `Invoke-Expression`, `\biex\b`, `-EncodedCommand`, `\[scriptblock\]::Create` |
| Download e execução | `DownloadString`, `DownloadFile`, `Invoke-WebRequest.*\|\s*iex`, `Start-BitsTransfer` |
| Política e defesa | `Set-ExecutionPolicy`, `Add-MpPreference`, `Set-MpPreference`, `-ExecutionPolicy Bypass` (legítimo em scripts do projeto; conferir a origem) |
| Matar por nome | `taskkill /IM`, `Stop-Process -Name`, `Get-Process \w+ \| Stop-Process` — derruba outras instâncias |
| Comando concatenado | `cmd /c` com variável interpolada, `Start-Process .* -ArgumentList "\$` |
| Caminho reservado | nomes `CON`, `PRN`, `AUX`, `NUL`, `COM\d`, `LPT\d` como nome de arquivo vindo de fora |

## GitHub Actions

| Risco | Padrão |
|---|---|
| Código do PR com segredo | `pull_request_target` |
| Injeção em shell | `\$\{\{\s*github\.event\.(pull_request|issue|comment|head_commit)` dentro de `run:` |
| Permissão larga | `permissions:\s*write-all`, `contents:\s*write`, `id-token:\s*write` |
| Action móvel | `uses:\s*[^@]+@(v\d|main|master)` (sem SHA de 40 caracteres) |
| Falha engolida | `continue-on-error:\s*true`, `\|\|\s*true` |

## Segredos (formato)

Procure a forma, **nunca imprima o valor** — mostre só arquivo e linha:

- `AIza[0-9A-Za-z_-]{35}` (Google API), `sk-ant-[0-9A-Za-z_-]+` (Anthropic),
  `ghp_[0-9A-Za-z]{36}`, `github_pat_`, `-----BEGIN [A-Z ]*PRIVATE KEY-----`,
  `"refresh_token"\s*:`, `"client_secret"\s*:`.
- Arquivos que não deveriam estar versionados: `.env`, `token.json`,
  `client_secrets.json`, `*.pem`, `*.pfx`, `*.db` — confira com
  `git ls-files | Select-String` e `git log --all --oneline -- <arquivo>`.

## LLM e prompt injection

- Onde texto externo entra em prompt: procure a montagem do prompt (f-string
  ou template) e rastreie a origem de cada variável (transcrição, título,
  comentário, página, nome de arquivo).
- Onde a saída do modelo vira ação: `json.loads` da resposta seguido de
  caminho, comando, SQL ou chamada de API.
- CLIs de agente chamadas como subprocesso (`claude -p`, `agy -p`, `codex`):
  quais ferramentas elas ganham? Rodam em qual diretório (ele tem `CLAUDE.md`
  ou `AGENTS.md` que muda o comportamento)? Com limite de turnos?
