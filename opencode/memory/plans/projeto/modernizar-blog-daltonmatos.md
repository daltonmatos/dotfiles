---
name: modernizar-blog-daltonmatos
description: Modernizar o daltonmatos.com (Hugo atualizado e tema novo) para deixar o blog pronto para novos posts.
type: plan
cards: []
repos: [daltonmatos.com]
tags: [blog, hugo, tema, github-pages, manutencao]
updated: 2026-12-12
status: ativo
---

# Modernizar o blog (daltonmatos.com)

## Objetivo

Deixar o `daltonmatos.com` com uma **toolchain atual** — Hugo recente e um tema
mantido — de modo que escrever e publicar um post novo não dependa de um Hugo de
2021 nem de gambiarras no tema.

## Contexto (2026-12-12)

- Repo: `~/src/daltonmatos.com` (clone novo, flat; GitHub
  `daltonmatos/daltonmatos.com`). Site **Hugo**, `languageCode: pt-br`,
  `publishDir: docs/` (o site gerado é **commitado** para o GitHub Pages).
- Tema: `hyde-hyde` (commit `640ff27`, de **2019**) — **gitignored**
  (`.gitignore` tem `themes/`), então cada clone precisa buscá-lo.
- Permalinks: `posts: /:year/:month/:slug/` e o `:slug` cai no **título**
  (ex.: `docs/2021/04/asyncworker-recebendo-parametros-...`). URLs existentes
  precisam ser preservadas.
- O `hugo` do apt (0.154.5) **não compila** o tema: `_internal/google_analytics_async`
  removido, `.Site.GoogleAnalytics`/`.Site.DisqusShortname` não existem mais e o
  `highlight-js.html` tem expressão de template inválida (`(not X) and Y`).
- Para o post do Anne Pro 2 foi usado um **Hugo 0.88.1 extended** de
  `/tmp/opencode/hugo088/` com 3 correções locais no tema (gitignored) — serviu
  para o preview, mas não é solução de longo prazo.

## Escopo e decisões em aberto

1. **Tema**: avaliar
   - (a) **hyde-hyde atualizado** (fork/upstream) — visual atual, menor atrito;
   - (b) migrar para um tema mantido (PaperMod, Blowfish, Congo…) — mais trabalho,
     mais futuro.
   Critérios: parecido com o visual atual, manutenção ativa, suporte ao Hugo
   recente, realce de sintaxe, tags/RSS, e (desejável) busca.
2. **Hugo**: versão alvo (última estável) e **como** roda — `apt` (0.154 hoje),
   binário oficial ou CI. Definir o mínimo suportado.
3. **Build/deploy**: hoje `docs/` é commitado. Avaliar **GitHub Actions** para
   buildar e publicar (Pages via artifact) e eventualmente tirar `docs/` do repo.
   Cuidado: mudar o modelo de publicação exige ajuste no Pages.
4. **Conteúdo**: migrar os **27 posts** sem mudar URLs; conferir links internos,
   shortcodes (`{{<gist>}}` está deprecado no Hugo novo) e imagens.
5. **Realce de sintaxe**: hoje o tema usa **highlight.js 9.13.1 via CDN**
   (`highlightjs: true`, `highlightjsstyle: atom-one-dark` em `config.json`) e o
   resultado está **ruim** nos blocos de shell/texto (fonte, contraste,
   espaçamento) — observado em 2026-12-12 no post do Anne Pro 2. Avaliar trocar
   pelo **Chroma nativo do Hugo** (build-time, sem JS/CDN, estilo legível) ou
   atualizar o highlight.js; precisa funcionar bem para `sh`, `text`, `json`,
   `go`, `yaml` e manter o visual do site.
6. **Limpeza**: analytics/Disqus (se não usados, remover de vez, não só
   desligar); shortcodes antigos; `.gitignore` do tema (passar a versionar ou usar
   Hugo Modules).

## Tarefas

- [ ] escolher tema + versão do Hugo (comparar 2 opções em branch);
- [ ] protótipo: branch `chore/modernizar-hugo` com o tema escolhido e o Hugo
      alvo, build local verde;
- [ ] validar URLs dos 27 posts (mesmos permalinks) + RSS/sitemap/tags;
- [ ] decidir build/deploy (local vs Actions) e ajustar o Pages;
- [ ] remover analytics/Disqus/shortcodes mortos;
- [ ] trocar/ajustar o **realce de sintaxe** (Chroma nativo × highlight.js atual) e
      validar em blocos `sh`/`text`/`json`/`go`/`yaml`;
- [ ] atualizar o README (como rodar: `hugo server`, versão do Hugo, tema);
- [ ] publicar e conferir o site no ar.

## Próximo passo

Comparar **duas opções** de tema (hyde-hyde atualizado × um tema mantido) num
branch, com o Hugo mais recente, e escolher a que preserva o visual/URLs com
menos atrito. A decisão destrava o resto.

## Links

- Repo: `~/src/daltonmatos.com` (GitHub `daltonmatos/daltonmatos.com`)
- Tema atual: https://github.com/htr3n/hyde-hyde (commit `640ff27`)
- Hugo releases: https://github.com/gohugoio/hugo/releases

## Notas

- O projeto do post do Anne Pro 2 (`post-annepro2-bluetooth`) está em outra branch
  (`post/annepro2-bluetooth`); a modernização deve ir numa branch própria para não
  misturar.
- Repo é **clone flat** (p-05: layout `<repo>/main` não aplicado); não normalizar
  sem OK.
- `docs/` é artefato gerado e commitado — qualquer mudança de build precisa
  regenerá-lo.
