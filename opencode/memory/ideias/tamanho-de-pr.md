---
name: tamanho-de-pr
description: Definir um limite de tamanho para os PRs que abrimos e um método único de medir esse tamanho.
type: idea
cards: []
repos: []
tags: [processo, pr, review, medicao]
updated: 2026-12-07
---

# Tamanho de PR (e como medir)

## O que é

Definir (a) um **limite** para o tamanho dos PRs que abrimos e (b) um **método único de medir** esse tamanho — para a conversa não virar "esse PR está grande" sem número, e para a decisão de quebrar deixar de ser no olho.

Um ponto de partida existe (usado num card de débito técnico): conta linhas adicionadas/removidas por arquivo, separa teste de código produtivo e ignora linha em branco e comentário. **Limitações conhecidas:** não trata comentário de YAML (o `#`) — o chart saiu inflado por isso; e o `cd` está cravado num repo específico (quando virar regra, o repo tem que vir por argumento).

```bash
#!/usr/bin/env bash
# Mede o tamanho (linhas produtivas) de um conjunto de arquivos do diff.
# "Produtiva" = linha adicionada/removida que não é em branco nem comentário.
# Uso: prsize.sh <label> <arquivo...>   (rodar de dentro do repo)
cd "$(git rev-parse --show-toplevel)" || exit 1

is_test() { case "$1" in *_test.go) return 0 ;; *) return 1 ;; esac; }

prod_count() { # $1 = file -> "added removed"
  local f="$1"
  if git ls-files --error-unmatch "$f" >/dev/null 2>&1; then
    local a d
    a=$(git diff -U0 -- "$f" | grep -E '^\+[^+]' | cut -c2- \
        | grep -vE '^[[:space:]]*$|^[[:space:]]*//|^[[:space:]]*\*|^[[:space:]]*/\*' | wc -l)
    d=$(git diff -U0 -- "$f" | grep -E '^-[^-]' | cut -c2- \
        | grep -vE '^[[:space:]]*$|^[[:space:]]*//|^[[:space:]]*\*|^[[:space:]]*/\*' | wc -l)
    echo "$a $d"
  else
    echo "$(grep -vE '^[[:space:]]*$|^[[:space:]]*//' "$f" | wc -l) 0"
  fi
}

label="$1"; shift
ta=0; td=0; tta=0; ttd=0
printf '%-46s %8s %8s\n' "arquivo" "add" "del"
for f in "$@"; do
  read -r a d <<<"$(prod_count "$f")"
  if is_test "$f"; then tta=$((tta+a)); ttd=$((ttd+d)); kind="teste"
  else ta=$((ta+a)); td=$((td+d)); kind="prod "; fi
  printf '%-46s %8s %8s  %s\n' "$f" "$a" "$d" "$kind"
done
echo "-------------------------------------------------------------------"
printf '%-46s %8s %8s\n' "SUBTOTAL produtivo (sem teste)" "$ta" "$td"
printf '%-46s %8s %8s\n' "SUBTOTAL testes" "$tta" "$ttd"
printf '%-46s %8s %8s\n' "TOTAL" "$((ta+tta))" "$((td+ttd))"
```

## Por que pode valer

- PR menor é revisado e mergeado mais rápido — e o que vem atrás destrava antes.
- Hoje não temos critério nenhum: "pequeno/médio/grande" é impressão. Sem medida, a discussão "vale quebrar em dois?" não fecha.
- Apareceu na prática: quebramos um card em 3 PRs justamente para o fix crítico chegar antes na develop, e a decisão foi qualitativa.

## Pontos em aberto

- **O que conta:** só código produtivo? Teste entra? Comentário e branco saem? YAML/Helm conta como código? Texto de descrição (string longa de prompt de tool) pesa igual a lógica?
- **Métrica:** linhas adicionadas, ou adicionadas + removidas? Arquivos tocados? Áreas distintas do repo? Provavelmente é uma combinação (linhas + arquivos), não um número só.
- **Limite:** um número único, ou faixas (pequeno/médio/grande) com regra explícita de quando quebrar?
- **Assimetria refactor × comportamento:** um renomear mecânico infla linhas e é o mais fácil de revisar; um PR pequeno que muda comportamento pode ser o mais arriscado. O número bruto pune o primeiro e absolve o segundo.
- **PR empilhado:** quando quebrar gera PRs empilhados, o review é sequencial — isso deveria entrar na conta?
- **Exceções:** PR de dependabot, revert, correção de incidente.

## Gatilho para retomar

Quando bater a dúvida "quebro esse PR?" sem critério — ou quando um PR nosso passar de ~100 linhas produtivas e a decisão tiver que ser tomada no olho.
