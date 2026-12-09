# p-11. Slack (via MCP)

- **A entrada da tool é Markdown, convertida pro mrkdwn do Slack.** Então:
  - `**negrito**` (markdown) → `*negrito*` (Slack) = negrito
  - `*itálico*` (markdown) → `_itálico_` (Slack) = itálico
  - **Regra prática:** pra negrito use `**...**`; pra itálico, `*...*`.
    (Mandei `*...*` esperando negrito e saiu itálico — erro real.)
- **Citar/endereçar pessoa: usar a menção, não o nome solto.** Quando o ID for
  conhecido, use a menção do Slack — `<@U…>` (ou `<@U…|Nome>`) para pessoa e
  `<!subteam^S…>` para subteam — em vez de escrever o nome em texto. O nome solto
  **não notifica** e pode resolver errado. (Erro real de 2026-12-08: chamei a pessoa
  pelo primeiro nome em texto em vez de mencionar.)
- **Não fazer BUSCAS no Slack sem avisar e receber OK.**
- **Mensagem NOVA num canal → sugerir título (1 linha) + corpo e postar em thread**
  (título = mensagem-pai; corpo = 1º reply). É o formato padrão; mensagem única só
  quando o recado couber numa linha.
- **Nova mensagem num canal com título + corpo em thread — exige DUAS chamadas.** O
  envio **não** separa título/corpo sozinho: o que for mandado de uma vez sai como
  **uma** mensagem única. Pro formato de thread (título = **mensagem-pai**, corpo =
  **1º reply**):
  1. **postar o título** (uma linha) no canal e **guardar o timestamp** dessa
     mensagem (é o pai da thread);
  2. **responder na thread** dessa primeira mensagem, com o **corpo** rascunhado
     (apontando para o timestamp do pai).
  Mandar título+corpo de uma vez só faz sair **tudo numa mensagem única** — foi o
  erro real de 2026-12-04. **Avisar sempre, antes de postar, que o título vira o pai
  da thread e o corpo entra como reply.**
- **Resposta dentro de uma thread existente NÃO leva título** — vai só o corpo.
- **Não há tool de editar/apagar mensagem** no MCP (só ler/buscar/enviar/agendar/
  rascunho/reagir/canvas). O que é enviado **fica** → revisar antes de postar.
- **Ao postar numa thread que é um `watch`, atualize o watch.** A tua mensagem passa a ser a
  "última vista": avança `last_seen_ts` (pro ts dela) e `last_checked` (agora).
- Sempre **mostrar o rascunho e esperar o OK** antes de enviar (mesma p-01).
