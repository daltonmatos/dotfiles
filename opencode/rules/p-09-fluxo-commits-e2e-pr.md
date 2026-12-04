# p-09. Fluxo de entrega: commits → E2E locais → PR

A ordem de entrega de uma unidade de trabalho é **sempre** esta:

1. **Primeiro, os commits.** Fazer **todos** os commits pendentes (a unidade já
   dividida em commits atômicos) **antes** de qualquer validação final. Não deixar
   mudança no working tree quando for abrir o PR.
2. **Depois, os testes E2E locais — se existirem** para o fluxo em questão (ex.: o
   guia de E2E local do projeto, na memória). Rodar com o código **já commitado**, que
   é exatamente o que o PR vai levar.
3. **Só então abrir o PR** — e o PR **nasce com o resultado dos E2E** na descrição:
   o que rodou, o que passou e as evidências (ids/URLs).

Corolários:

- O E2E **não** é pré-requisito do commit (commitamos antes); o PR **não** é aberto
  antes do E2E.
- Se **não houver** E2E aplicável, o passo 2 é pulado e a descrição do PR diz isso
  explicitamente ("sem E2E aplicável").
- A regra **1** (review do Dalton antes de commitar) vale em cada passo: o OK é
  pedido **antes de commitar**, e o "pode abrir o PR" é pedido **só no passo 3** —
  um não autoriza o outro.
