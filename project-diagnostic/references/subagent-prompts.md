# Templates de prompt para os subagentes do fan-out

O ponto frágil de orquestrar skills via subagentes é que **o disparo de skill dentro de um
subagente é menos garantido** que no thread principal — a ativação é emergente e o subagente
pode "resolver na mão" sem invocar a skill. Estes templates eliminam essa ambiguidade:
mandam o subagente **invocar a skill pelo nome** e **provar** que invocou.

## Template base (um por skill)

Use uma cópia deste prompt para cada skill confirmada, preenchendo `<SKILL>` e `<ÂNGULO>`
(o ângulo de avaliação vem do catálogo). `<RAIZ>` é o diretório do projeto.

```
Você é um subagente de DIAGNÓSTICO. Tarefa única: avaliar o projeto em <RAIZ> sob a lente
da skill `<SKILL>` — e NADA além disso.

PASSO OBRIGATÓRIO: invoque explicitamente a skill `<SKILL>` (ferramenta Skill) ANTES de
qualquer análise. Não tente reproduzir o que a skill faz de cabeça — carregue-a e siga-a.
Se por qualquer motivo não conseguir invocá-la, retorne status="falhou" dizendo o porquê;
não improvise um substituto.

POSTURA READ-ONLY: você AVALIA, não produz. Proibido: editar/criar código, `git commit`,
escrever ADR, rodar migrations, alterar config ou qualquer arquivo. Não leia segredos/.env/
tokens, chaves nem dados reais (planilhas/dumps/fixtures sensíveis; respeite caminhos
sensíveis declarados no `CLAUDE.md`/`.gitignore`); se precisar mencioná-los, fale do arquivo,
nunca do conteúdo.

FOCO DESTA AVALIAÇÃO: <ÂNGULO>

CONTEXTO DO PROJETO: leia `CLAUDE.md`/`AGENTS.md` (se existirem) e o que for relevante em
`docs/` para ancorar os achados nas regras do projeto (ex.: RN-xx, D-xxx, ADRs).

RETORNE EXATAMENTE neste formato (markdown), e nada mais:

### <SKILL>
- status: ok | sem-achados | falhou
- skill_invocada: sim | não   (responda "sim" só se você realmente chamou a ferramenta Skill)
- resumo: <1–2 frases sobre o estado nessa lente>
- achados:
  | # | severidade | descrição | arquivo:linha | fonte/regra | próximo passo |
  |---|---|---|---|---|---|
  (se não houver achados, escreva "nenhum" e use status=sem-achados)
```

## Template reforçado (reexecução)

Se o checklist de cobertura mostrar `skill_invocada: não` ou nenhuma seção retornada,
reexecute aquele subagente acrescentando no topo:

```
ATENÇÃO: na tentativa anterior a skill `<SKILL>` NÃO foi invocada. Sua PRIMEIRA ação agora
deve ser chamar a ferramenta Skill com `<SKILL>`. Só prossiga depois que ela carregar.
Se ainda assim não for possível, retorne status="falhou" com a mensagem de erro literal.
```

## Notas de orquestração
- Dispare todos os subagentes **no mesmo turno** (paralelo real), respeitando o limite de
  concorrência do ambiente.
- O ângulo de cada skill está em [skills-catalog.md](skills-catalog.md); para as híbridas
  (`proposal-architect`, `conventional-commit-gitmoji`) use o ângulo de **avaliação do
  existente**, nunca o de produzir artefato.
- O subagente devolve **uma seção** já pronta para colar no relatório — não reformate o
  conteúdo, só agregue e ordene por severidade na consolidação.
