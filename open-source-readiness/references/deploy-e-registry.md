# Deploy padronizado, registry privado e home server (Pilar 3, profundo)

> Leia quando o projeto precisar de **deploy** (serviço/app rodando), não só
> distribuição de binário. Mantém o "mínimo" simples — shell + Docker Compose + home
> server. Não suba para Kubernetes sem gatilho real.

## Por que padronizar o deploy

O ganho não é estético. Quando **todo** projeto seu expõe o mesmo `bin/deploy`, o agente
LLM não precisa decorar comando nenhum: "deploy o Frank FBI" → ele roda `bin/deploy` e
acabou. O script é a **documentação executável** do processo, e a padronização é o que
torna a automação confiável de olhos fechados.

Regra prática: **o mesmo `bin/deploy` em todos os projetos**, variando só o
`config/deploy.env`.

## Anatomia do `bin/deploy` (ver assets/bin-deploy.sh)

Um shell script simples, idempotente, que faz na ordem:

1. **Carrega `config/deploy.env`** (host, usuário SSH, nome da imagem, registry).
2. **Build** da imagem Docker localmente (ou puxa o artifact já compilado).
3. **Push** para um registry.
4. **SSH** no host remoto e `docker compose pull && docker compose up -d`.

Falha cedo (`set -euo pipefail`), ecoa cada etapa, e nunca embute segredo no código.

## Registry privado com Gitea

[Gitea](https://github.com/go-gitea/gitea) traz um **registry Docker privado** embutido
— suficiente para um home server, sem depender do Docker Hub. Aponte o
`config/deploy.env` para ele (`REGISTRY=registry.meudominio.com`).

## Produção: Docker Compose + home server

- `docker-compose.yml` em produção, com a imagem versionada (tag = versão do release).
- **Containers rodam como usuário não-root** (segurança básica).
- Arquitetura deliberadamente caseira: um home server resolve a maioria dos projetos
  pessoais/open source sem custo de nuvem.

## Segurança (inviolável)

- `config/deploy.env` **nunca** é versionado → entra no `.gitignore`.
- Versione apenas `config/deploy.env.example` **sem valores** (só as chaves e comentários).
- Tokens/credenciais via variáveis de ambiente ou secrets do CI, nunca no repositório.
