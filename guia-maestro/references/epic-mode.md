# Modo Épicos — um Chip conduz o épico inteiro

No modo Épicos, o Guia não despacha um Chip por demanda: despacha **um Chip por
`E-NNN`**, e esse Chip é responsável por TODAS as demandas filhas daquele épico, do
começo ao merge na main. É o único cenário em que um "Chip" lida com várias
unidades de trabalho — mas ele continua sendo uma folha da árvore (não cria outros
Chips via `spawn_task`; ver SKILL Regra 2).

## A síntese do épico (gate antes de criar o Chip)

Antes de criar o Chip, apresente e espere "aceitar"/"cancelar":

```
### Épico <E-NNN> — <título imperativo>
- Explicação simples: <o que esse épico entrega, em termos de funcionalidade, por
  que agora, e o que melhora na prática — sem jargão técnico>
- Demandas filhas: <D-NNN título> · <D-NNN título> · ... (ordem de dependência)
- Arquivos previstos (agregado de todas as filhas): <paths>
- Modelo sugerido: opus (padrão para épico — escopo maior e decisões encadeadas);
  sonnet só se o épico for pequeno e mecânico
- Riscos / locks: <nenhum | arquivo travado → [unlock:<id>]>
- Pronto quando: <todas as D-NNN filhas em `ready`, branch mergeada na main, worktree
  removido>

Aceitar e criar o Chip do épico, ou cancelar?
```

## O prompt do Chip de épico (copiar, preencher, enviar via `spawn_task`)

```
Você está conduzindo UM ÉPICO do Guia Fluxo (E-NNN) do início ao merge na main. Você
não tem contexto de nenhuma outra conversa — tudo que precisa está aqui.

## Épico
<E-NNN>: <título>. <explicação: o que muda e por quê>.

## Isolamento — obrigatório, sem exceção
Antes de qualquer edição, crie um worktree/branch isolado para este épico:
  git worktree add ../wt-E-NNN -b epic/E-NNN
Todo o trabalho abaixo acontece DENTRO desse worktree. Nunca edite a árvore
principal diretamente — outros épicos/Chips podem estar rodando nela ao mesmo
tempo, e `guia:finish`/`ready` fazem `git add -A`, então qualquer edição sua fora
do worktree pode ser varrida para o commit de outra demanda/épico (e vice-versa).
Note: `.guia/tasks.json` é gitignored — é local a cada worktree, não compartilhado
via git. As demandas que você abrir aqui não vão aparecer no `tasks.json` da árvore
principal; mantenha você mesmo o rastreio dos D-NNN e reporte-os claramente — o
Guia reconcilia o estado depois do merge.

## Demandas filhas (ordem de dependência)
1. D-<NNN> — <título> — arquivos previstos: <paths>
2. D-<NNN> — <título> — depende de D-<NNN acima> — arquivos previstos: <paths>
...

Demandas SEM dependência entre si podem rodar em paralelo usando o `Agent` tool
internamente — nunca `spawn_task` (isso criaria um sub-Chip e quebra a Regra 2: a
paralelização aqui é interna ao mesmo Chip/worktree, não um novo Chip). Se houver
qualquer dúvida sobre overlap de arquivo entre duas demandas "paralelas", trate-as
como sequenciais — dentro do mesmo worktree, duas tarefas paralelas ainda podem se
contaminar via `git add -A` exatamente como Chips concorrentes na árvore principal.

## Para cada demanda filha
1. Abra com `guia:<feature|bug|chore> --context "<objetivo condensado>"`, anote o
   D-NNN retornado (marque o épico-pai se o comando aceitar, ex. `--under E-NNN`).
2. Implemente estritamente dentro dos arquivos previstos daquela demanda.
3. Antes de commitar, confirme por pathspec — NUNCA `git add -A`/`git add .`/
   `git commit -a`:
     git status --porcelain
     git diff --cached --name-only
     git add -- <seus arquivos> [<seus arquivos> ...]
     git commit -- <seus arquivos> [<seus arquivos> ...]
   A lista de staged deve conter só os arquivos desta demanda + bookkeeping
   `.guia/*` esperado. Qualquer arquivo fora disso pertence a outra demanda
   filha rodando em paralelo — não o inclua; comente no resultado final.
4. Commit no padrão do projeto (Conventional Commits + gitmoji, `<emoji>
   <tipo>(D-NNN): <descrição imperativa>`, `Co-Authored-By:`). Arquivo travado exige
   `[unlock:<id>] motivo: <razão>` — rode o `bin/check-lock.py` do projeto contra
   os arquivos staged antes do commit final, se existir.
5. Rode `guia:ready D-NNN --file ... --summary ... --validation ...` para aquela
   demanda antes de passar para a próxima.

## Ao terminar todas as demandas filhas
1. Confirme `git status --porcelain` vazio dentro do worktree.
2. Rode as validações agregadas do épico (build/teste da área tocada).
3. `git rebase <main>` no branch do épico; resolva conflitos se houver.
4. Da árvore principal: `git merge --ff-only epic/E-NNN`; depois
   `git worktree remove ../wt-E-NNN` e `git branch -d epic/E-NNN`.
5. Reporte os commits finais **em main** (não no branch do épico) — é contra main
   que o Guia valida.

## Hard limits (não quebrar)
- NÃO use `spawn_task` para as demandas filhas — você mesmo as executa, sequencial
  ou com `Agent` tool interno quando comprovadamente independentes.
- NÃO use `git add -A` em nenhum commit, nem dentro do seu worktree.
- NÃO rode `guia:finish` — isso é decisão do desenvolvedor; você para em
  `guia:ready` para cada demanda filha.
- Se descobrir uma demanda NOVA fora do escopo do épico, não a crie: descreva-a no
  resultado final e pare — o Guia leva ao desenvolvedor para aprovação.
- Não deixe o worktree aberto nem a main suja ao final.

## Resultado final
Reporte: E-NNN, cada D-NNN filha (status + commits), a validação agregada, a
confirmação do merge/remoção do worktree, e qualquer demanda derivada percebida.
```

## Validando um épico (quando o Chip reportar)

Adapte o checklist de `validation.md` para a unidade "épico":

1. Todas as D-NNN filhas em `ready` (ou já validadas, se o desenvolvedor confirmou).
2. `git status --porcelain` limpo NA MAIN (prova de que o merge realmente aconteceu,
   não só no branch do épico).
3. O branch/worktree do épico não existe mais (`git worktree list` / `git branch`).
4. Se alguma filha tocou arquivo travado, o commit carrega `[unlock:<id>]`.
5. Provenance: para cada arquivo previsto do épico, `git log -1 -- <file>` aponta
   para um commit deste épico (nenhuma filha de outro épico concorrente o pegou).

Se algo não fechou, **não libere a próxima onda de épicos** — mesma lógica de
"wave not green" do modo Demandas.
