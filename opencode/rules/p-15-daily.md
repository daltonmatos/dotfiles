# p-15. Daily — quando e como registrar (autonomia)

O **daily** (`memory/{personal,work}/daily/<YYYY-MM-DD>.md`) é **síntese derivada**: um **índice
navegável** do dia, com **ponteiros** pro que é fonte da verdade (plano, PR, watch). Ele **não** é
um diário de tudo o que aconteceu, nem uma transcrição — é o **índice** do dia.

## Bucket — sempre `work/`

Grave as memórias de daily **sempre** no bucket **`work/`**, a não ser que o Dalton peça
**explicitamente** que seja no bucket `personal/`.

**Máquina sem o bucket `work/`** (sem o repo privado — `~/.config/opencode/memory/work` não
existe): **não crie nada em silêncio**. Avise que o bucket não está montado e **pergunte** — o
registro pode ir pro `personal/` (e aí vale a **sanitização**: nada de nome interno/Jira, porque o
`personal/` é publicado) ou simplesmente não ser feito. **Nunca** crie `memory/work/...` quando o
link não existe: isso vira um diretório avulso fora dos dois repos (não versionado, invisível nos
dois buckets).

## Quando — o gatilho é o FECHO, não o tempo nem o tamanho

**Fechar um laço** = mudou o estado de algo que **tem ponteiro**:

- card/PR: aberto, aprovado, mergeado, movido (ex.: → `Done`);
- thread/watch: resposta postada que resolve/avança, OK recebido, chamado fechado;
- decisão tomada que foi pro plano (`plans/card/<KEY>.md`);
- artefato de memória criado (watch/plano/conhecimento) — a daily registra que nasceu.

**Teste mecânico:** *"isso mudou o estado de algo que tem ponteiro?"* → **sim**, registra; **não**,
pula. Ler, explorar, hipótese, rascunho não enviado: **não** entra.

**Gatilho mais simples de todos:** **antes de responder "feito" ao Dalton, escrevo a linha na daily.**

## Como — duas fases (a fase 1 é quase sem julgamento)

1. **Durante o dia (append cru):** **uma linha** por fecho, com o **ponteiro** (o link do PR/card/
   thread + o `plans/...`/`watches/...`). Sem decidir "importância" — se tem ponteiro, entra.
   Barato: o contexto já está na sessão.
2. **No fim do dia (consolidar):** reorganizar o acumulado no formato dos dailies existentes
   (**Resumo executivo** · seções por tema · **"Em aberto no dia"**).

## Saída — antes de dizer "feito"

Passada mecânica **no artifact**, não na memória de ter checado (achado 22/12: o resumo da
daily saiu sem o título na 1ª menção — a regra existia, faltou rodar a checagem):

- `grep -nE "[A-Z][A-Z0-9]+-[0-9]+|PR #" <arquivo>` → a **primeira** ocorrência de cada key
  de card/PR confere com a **p-07** (estilo de menção de card/PR).
- Ponteiros `plans/…`/`watches/…` apontam para arquivo que existe.
- Frontmatter com `updated` de hoje.

## Autonomia

- **Pode** criar/anexar na daily **do dia** **sem pedir OK** — é aditivo, é memória nossa, e o custo
  de perguntar é maior que o de registrar. Ainda assim, **mostre o path e o conteúdo** depois
  (convenção da memória).
- **Nunca** reescrever entradas antigas do dia nem dias passados em silêncio; **nunca** inventar
  (a daily é derivada — a fonte é o plano/PR/watch).
- **1 arquivo por dia**; **buracos ok** (dia sem atividade = sem daily) — mas dia **com** atividade e
  **sem** daily é um buraco a fechar no **fecho da sessão**.
