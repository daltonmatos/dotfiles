# p-14. Artefatos da memória — onde os dados citados moram

Toda memória é um `.md`. Quando ela cita um **artefato** (script, payload, dump, captura,
backup, rascunho), o artefato precisa de um lar que **sobreviva** e que **case com o bucket** da
memória. `/tmp` **nunca**: é limpo no boot e o ponteiro vira link quebrado.

## Duas classes, dois lares

| Classe | Exemplos | Lar |
| --- | --- | --- |
| **Conhecimento** — texto ou **código-fonte**, pequeno, não-secreto | **código** (script, probe, `.go`), payload/schema, patch, rascunho de descrição, config | **dentro da memória**, versionado no bucket certo |
| **Runtime** — só o **produto de uma execução** | binário **compilado**, log, captura de payload, backup/segredo | **dir estável do usuário** (`~/e2e-<fluxo>/`), **fora do repo** |

O runtime fica fora porque é **reprodutível** pela receita (um `go build`, um log) — versionar só
gera ruído — e porque **segredo não entra em repo**.

**Fonte × produto:** o **fonte** (o `.go`, o script) é **conhecimento** — mora com quem o cita (o
plano/knowledge), pra o ponteiro nunca apontar pra código inexistente e o artefato poder ser
**recompilado**. No dir estável fica só o **produto** da execução (o binário buildado, o log, a
captura). Ex.: `plans/card/<KEY>/probe.go` (fonte) × `~/e2e-<fluxo>/<binário>` + `<fluxo>.log`.

## Onde, dentro da memória

- **Plano de card:** a **mesma regra** — `plans/card/<KEY>.md` **+** `plans/card/<KEY>/`.
- **Conhecimento / ideia / watch / plano de projeto:** o `.md` é a entrada; o apoio vai numa
  pasta de **mesmo slug ao lado** — `<slug>.md` **+** `<slug>/`.
- **Pequeno e único** (um payload de 5 linhas): **inline** no próprio `.md`, em bloco de código.
  É o default; a pasta é para quando há **vários** arquivos ou um é **longo**.
- Cite sempre **caminho relativo** (`<slug>/x.sh`, `plans/card/<KEY>/x.json`) — nunca o absoluto
  do dotfiles.
- No bucket `personal/` (publicado) o artefato também passa pela **sanitização**: sem nome interno
  de sistema, chave de projeto ou identificador de conta.

## Artefato que sumiu

Não deixe o ponteiro morto enganando a próxima sessão: marque **PERDIDO** no lugar (com a data e,
se der, como reconstruir).

## Por quê

- Ponteiro para `/tmp` é **perda programada** — já custou scripts de E2E e o schema de um payload.
- Onde a convenção do **dir estável** existia, os artefatos sobreviveram.
