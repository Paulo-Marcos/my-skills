---
name: kaizen
description: >-
  Fecha o ciclo "todo erro vira regra": ao terminar uma demanda, sessão ou
  auditoria, levanta o que deu errado com evidência (portão que falhou,
  retrabalho, achado de auditoria, suposição desmentida, comando que precisou
  de segunda tentativa), acha a causa raiz, escolhe o lar mais forte para a
  lição — de preferência um portão automático que falha sozinho; só depois
  regra escrita (rules/AGENTS.md do projeto, skill global) ou memória — e
  propõe cada mudança com diff, aplicando só com aprovação. Use quando o
  usuário disser "kaizen", "o que aprendemos", "retrospectiva dos erros", "isso
  não pode acontecer de novo", "transforma esse erro em regra", ao fechar uma
  demanda que teve retrabalho, ou depois de uma pr-audit/security-audit com
  achados. NÃO use para colher preferências de estilo ditas pelo usuário
  (convention-harvester) nem para consolidar memória rotineira (os hooks do
  ai-memory já fazem).
---

# kaizen

**Um erro que só fica na conversa acontece de novo.** Esta skill pega cada
tropeço com evidência e o transforma em algo que impede a repetição sem
depender de alguém lembrar.

A lição central, aprendida do jeito difícil: **regra que o agente confere
sozinho e declara "ok" não funciona.** Um portão de qualidade que pergunta ao
agente se os arquivos estão pequenos colhe "ok" em massa enquanto dezenas de
arquivos passam do limite. Por isso a escada abaixo começa pela máquina.

## 1. Colher os tropeços (só com evidência)

Releia a demanda ou a sessão e liste cada evento destes, com a prova:

- portão ou teste que falhou (e por quê);
- trabalho refeito: edição revertida, commit corrigido, número recalculado;
- achado de `pr-audit` ou `security-audit`;
- suposição que se mostrou falsa ("o ambiente está em dia", "isto só lê");
- comando que precisou de segunda tentativa por causa de plataforma, encoding
  ou permissão;
- algo que o usuário teve de corrigir.

Sem evidência na conversa, no git ou num log, não há tropeço. Sessão limpa →
diga isso e pare. Não invente lição para ter o que entregar.

## 2. Causa raiz, não sintoma

Para cada tropeço, pergunte "por que isso foi possível?" até chegar numa causa
que se possa **fechar**. Exemplo:

> Sintoma: a lista de exceções do pyright reprovaria no CI.
> Por quê? Foi medida num `.venv` desatualizado.
> Por quê? Nada avisa quando o `.venv` se afasta do `requirements`.
> Por quê? Três dependências não têm versão exata, e não há lockfile.
> Causa que se fecha: lockfile, mais o bootstrap avisando sobre desvio.

Pare na primeira causa que tem remédio concreto; não filosofe.

## 3. Escolher o lar — a escada da força

Suba até o degrau mais alto que resolve. Cada degrau abaixo depende mais de
alguém lembrar:

| Degrau | Lar | Quando |
|---|---|---|
| 1 | **Portão automático**: teste, lint, CI, hook, `deny` de permissão | a violação é detectável por máquina — sempre a primeira opção |
| 2 | **Ferramenta ou script** que faz do jeito certo por padrão | o erro vem de um passo manual repetido |
| 3 | **Rule por pasta ou AGENTS.md** do projeto | regra do projeto que a máquina não pega; entra na seção de armadilhas |
| 4 | **Skill global** (o repositório de skills do usuário) | vale para qualquer projeto; commit com o porquê |
| 5 | **Memória** (ai-memory ou memória do agente) | fato ou contexto, não regra de comportamento |

Se o remédio de degrau 1 ou 2 é grande demais para agora, vira **demanda no
backlog** (ex.: `guia chore`/`feature`, ou o tracker do projeto) com a causa raiz no contexto — e a regra
escrita (degrau 3–5) entra já, como ponte até lá.

Antes de propor, procure se a lição já está escrita em algum desses lares.
Se está e não impediu o erro, o problema é o degrau: suba um.

## 4. Propor, aplicar com aprovação

Uma linha por lição:

```markdown
| # | Tropeço (evidência) | Causa raiz | Lar (degrau) | Mudança proposta |
```

Depois, para cada item aprovado, o diff exato. Regra escrita é **curta, no
imperativo e com o porquê em meia frase** — texto longo não é lido. Commit no
repositório do lar, com a mensagem dizendo de onde veio a cicatriz.

Nada é escrito sem o "ok" do usuário item a item — exceto memória de fato
puro (degrau 5), que pode ser registrada direto, avisando.

## 5. Fechar

Liste o que entrou, onde, e o que virou backlog. Na próxima execução, confira
se alguma lição antiga se repetiu: repetição é sinal de que o degrau escolhido
era baixo demais.

---
Ideia do ciclo "cada linha de skill é uma cicatriz" de Fabio Akita; a escada
da força e o exemplo são deste repositório.
