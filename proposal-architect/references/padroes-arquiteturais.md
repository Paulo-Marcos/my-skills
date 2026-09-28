# Escada de complexidade — padrões arquiteturais em detalhe

Referência para o passo 3 do fluxo (right-sizing). Cada degrau traz: **quando vale a
pena**, **gatilho objetivo para subir**, **sinal de over-engineering** e **sinal de
under-engineering**. A regra-mãe está no SKILL.md: escolha o menor degrau que atende
os drivers atuais; só suba com dor medida.

## Índice
- [Degrau 0 — Script único](#degrau-0--script-único)
- [Degrau 1 — Monólito em camadas](#degrau-1--monólito-em-camadas)
- [Degrau 2 — Clean / Hexagonal](#degrau-2--clean--hexagonal-ports--adapters)
- [Degrau 3 — DDD tático](#degrau-3--ddd-tático)
- [Degrau 4a — Event-driven](#degrau-4a--event-driven)
- [Degrau 4b — CQRS](#degrau-4b--cqrs)
- [Degrau 5 — Microsserviços](#degrau-5--microsserviços)
- [Lateral — Serverless / FaaS](#lateral--serverless--faas)
- [12-Factor como drivers de infra](#12-factor-como-drivers-de-infra)

## Degrau 0 — Script único
- **Vale a pena:** automação, ETL pontual, protótipo, CLI, glue code; <~1k LOC; 1 dev.
- **Gatilho p/ subir:** responsabilidades misturadas que você precisa testar isoladas;
  mais de uma pessoa edita; lógica reusada em 2+ pontos.
- **Over-engineering:** criar `domain/`, `infra/`, interfaces e injeção de dependência
  para um script de 200 linhas.
- **Under-engineering:** um "script" de 5k linhas em produção que ninguém altera com
  segurança.

## Degrau 1 — Monólito em camadas
Controller → service → repository. **Default para a maioria das aplicações.**
- **Vale a pena:** CRUD, SaaS inicial, MVP, app web/API com domínio simples e estável.
- **Gatilho p/ subir:** regra de negócio vaza para controllers/SQL; testar a lógica
  exige subir banco/framework; acoplamento ao ORM dificulta troca/teste.
- **Over-engineering:** portas, adapters e mappers em CRUD puro sem regra relevante.
- **Under-engineering:** "fat controllers", SQL no meio da regra, sem fronteira testável.

## Degrau 2 — Clean / Hexagonal (Ports & Adapters)
Hexagonal, Onion e Clean são variações do **mesmo princípio**: isolar o núcleo de
domínio de UI, banco e frameworks via interfaces (ports) e implementações (adapters).
- **Vale a pena:** sistema de vida longa com regra não-trivial que muda; precisa trocar
  infra (banco, fila, provedor) sem reescrever o núcleo; testar o domínio sem I/O.
- **Gatilho p/ subir (→ DDD):** invariantes complexas espalhadas/duplicadas; modelo
  anêmico vira fonte de bugs; linguagem do negócio ambígua entre time e código.
- **Over-engineering:** Hexagonal + 3 camadas de interfaces para app 90% CRUD trivial.
- **Under-engineering:** regra acoplada ao ORM/HTTP, impossível de testar ou portar.

## Degrau 3 — DDD tático
Aggregates, Value Objects, Domain Events, Bounded Contexts.
- **Vale a pena:** domínio **complexo e central ao negócio** (core domain), regras
  evolutivas, vários especialistas de negócio, invariantes que precisam de uma
  fronteira de consistência (aggregate).
- **Over-engineering:** DDD tático em subdomínios genéricos/de suporte (cadastro,
  autenticação) que seriam CRUD ou biblioteca pronta. DDD em domínio simples = desperdício.
- **Under-engineering:** domínio rico tratado como CRUD anêmico, regras espalhadas em
  serviços de aplicação gigantes.

## Degrau 4a — Event-driven
Mensageria, pub/sub.
- **Vale a pena:** integração assíncrona, picos que precisam de buffer, reação a
  mudanças de estado (notificações, side-effects), desacoplamento temporal.
- **Gatilho p/ subir:** chamadas síncronas encadeadas criam acoplamento/fragilidade;
  precisa absorver picos; múltiplos consumidores do mesmo evento.
- **Over-engineering:** broker para request/response simples de baixa carga; "evento"
  onde uma chamada de função bastaria.
- **Under-engineering:** processo longo/bloqueante no caminho síncrono da request,
  derrubando latência e disponibilidade.

## Degrau 4b — CQRS
Separação de modelos de leitura e escrita.
- **Vale a pena:** assimetria forte leitura/escrita; otimizar/escalar leitura
  independentemente; auditoria/histórico (combina com Event Sourcing).
- **Over-engineering:** CQRS/Event Sourcing global no sistema inteiro. Aplique **só no
  bounded context que precisa**.
- **Under-engineering:** relatórios analíticos pesados no mesmo modelo transacional,
  contaminando latência de escrita.

## Degrau 5 — Microsserviços
- **Vale a pena:** sistema complexo demais para um monólito **e** times grandes que
  precisam deployar independentemente **e** partes com escala/tecnologia divergentes.
- **Pré-condições obrigatórias:** CI/CD maduro, observabilidade (logs/métricas/tracing),
  automação de deploy, cultura DevOps, fronteiras de domínio já entendidas.
- **Custos (o prêmio):** latência/falha de rede, consistência eventual, complexidade
  operacional, debugging distribuído.
- **Over-engineering (erro mais comum):** microsserviços com time pequeno / produto
  jovem / fronteiras incertas → "monólito distribuído".
- **Under-engineering:** monólito que múltiplos times grandes não conseguem mais
  deployar sem travar uns aos outros.

## Lateral — Serverless / FaaS
- **Vale a pena:** carga intermitente/imprevisível, event-driven por natureza, glue
  entre serviços gerenciados, terceirizar ops, custo em tráfego baixo/variável.
- **Gatilho:** custo de servidor ocioso > custo por invocação; picos esporádicos.
- **Over-engineering:** decompor sistema coeso de alto tráfego constante em dezenas de
  funções (cold starts, limites de tempo, custo alto sob carga sustentada).
- **Under-engineering:** rodar tarefa event-driven rara em servidor 24/7.

## 12-Factor como drivers de infra
Fatores que realmente dirigem a escolha de arquitetura/infra:
- **Processes (stateless)** → habilita escala horizontal; estado em memória/sessão
  local trava o sistema no degrau de baixo.
- **Concurrency (scale-out)** → escalar horizontal (mais instâncias) vs vertical.
- **Backing services anexados** → trocar banco/fila/cache por config; pré-requisito de
  portabilidade.
- **Config no ambiente** → separa código de ambiente; pré-requisito de CI/CD.
- **Disposability** → startup/shutdown rápidos; habilita autoscaling e serverless.
- **Dev/prod parity** → menos surpresa de deploy; divergência alta encarece operar
  arquiteturas complexas.

## Estratégia de evolução (Fowler)
Comece com 2–3 serviços grossos (ou um monólito modular) e vá "descascando
microsserviços pelas bordas", mantendo um núcleo estável. Monolith-first também ajuda a
**descobrir as fronteiras (bounded contexts) certas** pelo uso real antes de
cristalizá-las em serviços.
