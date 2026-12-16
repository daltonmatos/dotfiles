# p-07. Respostas

- Em pt-BR; fatos do código com `arquivo:linha`; hipóteses marcadas como tal.
- Dizer SEMPRE o worktree/branch quando pedir que ele olhe algo.
- **Item com link → texto clicável, nunca URL crua.** Ao exibir no chat — ou escrever em
  texto externo em Markdown (descrição de PR/Jira, comentário) — um item que tenha link
  (card/PR/issue, thread do Slack, página, repo, arquivo de memória), aninhe o link no
  texto: `[texto](url)`, em vez de colar a URL. Vale em lista, tabela e citação de fonte;
  o `texto` diz o que é (`[PR #347](…)`, `[FPSF-13140](…)`, `[thread](…)`).
- **Exceção:** quando a URL *é* o dado a copiar (comando, config, `curl`), vai crua, em
  `` ` ``. No **Slack** o formato é o do mrkdwn (`<url|texto>`) — ver `p-11`.
- **Card do Jira → o título na 1ª menção — só no chat e nas memórias.** No **chat** e nas
  **memórias** (`plans/`, `conhecimento/`, `watches/`, `daily/`, `current.md`), ao mencionar um card,
  ponha o **título** logo depois do key — **só na 1ª menção** dele naquela resposta/arquivo; adiante,
  só o key: `[FPSF-13179](…)` (**Portal: bloquear a criação de app quando o usuário não tem conta no
  GitHub**) … e depois `FPSF-13179`. **Fora daí não vai título:** no **Slack** e no **texto externo**
  (Jira, PR) fica **só o link** — a resposta fica curta e quem lê já está na ferramenta, com o link à mão.
- **Ao responder alguém, use a menção/handle da pessoa — nunca o nome solto.** Vale em qualquer
  plataforma e em qualquer resposta (inclusive a um comentário de review: a resposta abre com a
  menção de quem comentou). O nome em texto **não notifica** e pode resolver errado. Sintaxe por
  plataforma: `@handle` no GitHub, `<@U…>` no Slack (`<!subteam^S…>` para subteam — ver `p-11`), a
  menção nativa no Jira.
- **Resposta a comentário de review cita o hash do commit que resolve.** O hash fecha o ciclo entre o
  comentário e a mudança. Duas formas:
  - o commit **é** o que o reviewer pediu → **`Feito. <hash>`** (curto, nada mais);
  - houve o fix **e** precisa explicar algo (ou discordar) → a resposta normal e, **no fim, em linha
    nova**: **`ref: <hash>`**.
  - **No comentário, o hash vai puro (sem crase):** é isso que faz o GitHub linká-lo ao commit (com
    hovercard); dentro de `` ` `` ele fica só como código, sem link. Nos outros canais a crase é
    indiferente, e link explícito (`[hash](url)`) é desnecessário — o puro já dá o `commit-link`.
  - Sem commit (mudou só a descrição/texto do PR): dizer o que mudou e onde — sem inventar hash.
