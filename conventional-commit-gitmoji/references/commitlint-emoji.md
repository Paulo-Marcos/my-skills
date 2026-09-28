# Manter emoji-antes-do-tipo passando no commitlint

**Hoje não é necessário.** Este projeto usa o hook `.githooks/commit-msg` do Guia
Fluxo, que valida **travas de arquivo (locks)** — não valida o formato da mensagem.
Logo, `✨ feat(escopo): ...` passa sem ajuste algum.

Esta receita é para o **futuro**: se o repo adotar `commitlint` (Conventional Commits
estrito), a regra padrão exige que o header **comece pelo tipo**, e o emoji inicial
quebraria a validação. Em vez de largar o emoji, ensine o parser a ignorá-lo.

## Opção A — `parserOpts.headerPattern` que tolera o emoji inicial

Em `commitlint.config.js`:

```js
module.exports = {
  extends: ['@commitlint/config-conventional'],
  parserPreset: {
    parserOpts: {
      // emoji unicode opcional + espaço, depois o conventional commit normal
      headerPattern: /^(?:\p{Emoji_Presentation}|\p{Extended_Pictographic})️?\s+(\w+)(?:\(([^)]+)\))?(!)?:\s(.+)$/u,
      headerCorrespondence: ['type', 'scope', 'breaking', 'subject'],
    },
  },
};
```

> O grupo do emoji fica **fora** das capturas: `type`, `scope`, `subject` continuam
> sendo o que o `config-conventional` espera, então as regras de `type-enum`,
> `subject-case` etc. seguem funcionando.

## Opção B — config gitmoji pronta
Pacotes como `commitlint-config-gitmoji` já trazem o `headerPattern` emoji-aware. Útil
se não quiser manter a regex à mão.

## Opção C — emoji DEPOIS dos dois-pontos
Se preferir não mexer no parser: `feat(escopo): ✨ resumo`. Mantém o prefixo
Conventional intacto e o emoji ainda aparece. **Não é o padrão deste projeto**
(decidimos emoji antes do tipo), mas é o caminho de menor atrito com commitlint estrito.

## Recomendação
Enquanto não houver commitlint, **mantenha o padrão**: emoji antes do tipo. Se um dia
adicionar commitlint, prefira a **Opção A** — preserva o padrão visual e a validação
estrita ao mesmo tempo.

Fontes:
- https://github.com/conventional-changelog/commitlint/issues/273
- https://www.npmjs.com/package/commitlint-config-gitmoji
- https://commitlint.js.org/reference/examples.html
</content>
