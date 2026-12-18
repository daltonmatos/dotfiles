---
name: modernizar-blog-daltonmatos
description: Modernizar o daltonmatos.com (Hugo atualizado e tema novo) para deixar o blog pronto para novos posts.
type: plan
cards: []
repos: [daltonmatos.com]
tags: [blog, hugo, tema, github-pages, manutencao]
updated: 2026-12-18
status: concluido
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
- Tema: `hyde-hyde`. O commit antigo `640ff27` (2019) **não compila** no Hugo
  0.154; o **master de 2025** (`25c8440`, "Fix Hugo deprecations") compila limpo.
  Antes o tema era **gitignored** (`.gitignore` tinha `themes/`).
- Permalinks: `posts: /:year/:month/:slug/` e o `:slug` cai no **título**
  (ex.: `docs/2021/04/asyncworker-recebendo-parametros-...`). URLs existentes
  precisam ser preservadas.
- O `hugo` do apt (0.154.5) **não compila** o tema: `_internal/google_analytics_async`
  removido, `.Site.GoogleAnalytics`/`.Site.DisqusShortname` não existem mais e o
  `highlight-js.html` tem expressão de template inválida (`(not X) and Y`).
- Para o post do Anne Pro 2 foi usado um **Hugo 0.88.1 extended** de
  `/tmp/opencode/hugo088/` com 3 correções locais no tema (gitignored) — serviu
  para o preview, mas não é solução de longo prazo.

## Estado (2026-12-12)

- **Baseline decidido: hyde-hyde atualizado** (master `25c8440`, 2025-11),
  **vendorado** em `themes/hyde-hyde/` (101 arquivos, 560 KB; removidos `.git`,
  `exampleSite`, `images`, `resources`). O `.gitignore` passou a ignorar
  `themes/*` exceto `themes/hyde-hyde/`; o `UPSTREAM.md` documenta origem e
  commit.
- **Hugo:** o `hugo` do apt (0.154.5 extended) builda o site **sem erros nem
  avisos** (132 páginas). Nenhuma instalação nova.
- **URLs:** os 30 posts foram preservados (mesmo permalink por título). Única
  diferença: a duplicata antiga `docs/2018/10/...-fácil/` (com acento) não é
  regerada; o canônico `...-facil/` existe. Como o build não limpa `docs/`, a
  página antiga continua no ar.
- **Mudanças no repo** (branch `chore/modernizar-hugo`, **sem commit**):
  `layouts/index.html` (GA antigo → `_internal/google_analytics.html` via
  `Site.Config.Services`), `layouts/shortcodes/gist.html` (embed local, já que o
  Hugo removeu o shortcode), `README.md`, `.gitignore` e o tema vendorado.
- **Preview:** `hugo server -M` (renderiza em memória) em
  `http://localhost:1313/`. Pegadinha: **sem `-M`** o server escreve em `docs/`
  (é o `publishDir`) e suja o repo.
- **Tema novo:** o Dalton quer ver uma **vitrine** (Blowfish, PaperMod e outros)
  e está aberto a trocar se gostar. Primeiro escolhido: **hugo-coder** (o demo
  “johndoe”), que ele gostou. Branch **`vitrine/hugo-coder`** (base
  `post/annepro2-bluetooth`, para incluir o post novo): `config.toml` no schema
  do coder, `config.json` e o `layouts/index.html` do hyde-hyde removidos, tema
  clonado em `themes/hugo-coder` (ignorado). Build OK (132 páginas, os 30 posts
  preservados), **Chroma nativo** no realce e gist embed funcionando. Preview em
  `http://localhost:1313/` aguardando a avaliação do Dalton. Ajustes pedidos e
  feitos: **home = último post, centralizada e sem o link “Ver todos”**
  (`layouts/home.html`), **perfil (foto/bio/links) só no About** via shortcode
  `{{< profile >}}` (`layouts/shortcodes/profile.html`; o layout `about/page.html`
  vazava para AVR/talks/gpg e foi removido) e **`/posts` agrupado por ano, sem
  paginação** (`layouts/posts/list.html`), inclusive nas **páginas de tag**
  (`layouts/_default/term.html`, mesmo formato). Menu sem duplicata: só “About”
  (removido o “Sobre” do `config.toml`; os menus de GPG/Palestras vêm do front
  matter). Últimos ajustes de vitrine: **Twitter removido** do `params.social`
  (só GitHub), **RSS no rodapé** (`layouts/_partials/footer.html`; o
  `<link rel="alternate">` do feed já vem do tema) e **dark mode como padrão**
  (`colorScheme = "dark"`).

## Escopo e decisões em aberto

1. **Tema** — *baseline resolvido*: hyde-hyde master (2025) compila no Hugo
   0.154 e preserva o visual. Depois: **vitrine** de temas mantidos (Blowfish,
   PaperMod e outros) para o Dalton avaliar uma troca; critérios: visual,
   manutenção ativa, Hugo recente, realce de sintaxe, tags/RSS e busca.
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

## Vitrine de temas (2026-12-12)

- Lab temporário em `/tmp/opencode/theme-lab` (não versionado), com o **mesmo
  post de código** em: **hugo-coder** (baseline), **Terminal** (panr),
  **Monochrome** (kaiiiz) e **Console** (mrmierzejewski). Preview em 1313
  (coder), 1314, 1315 e 1316; comparativo em `http://localhost:1317/`.
- Screenshots: `~/Pictures/theme-{terminal,monochrome,console}.png`.
- Achados: **Terminal** é dark por padrão e tem Chroma próprio, mas o conteúdo
  fica à esquerda; **Monochrome** é dark e centralizado, porém a página de post
  **não renderiza o título** (só TOC + conteúdo) na versão atual; **Console** é
  dark (via `prefers-color-scheme`), terminal-style e mostra título.
- **Nightfall** não builda sem **Dart Sass** (instalação extra, p-10 descartou);
  **Gruvbox** exige Go modules + `npm ci` — também fora. Ambos exigiriam OK de
  instalação.
- **Monochrome escolhido pelo Dalton** para ver o site inteiro: branch
  **`vitrine/monochrome`** (base `post/annepro2-bluetooth`), tema clonado em
  `themes/hugo-theme-monochrome` (ignorado), `hugo.toml` com dark, Chroma
  builtin, posts/tags por ano sem paginação e menu completo. Preview em
  `http://localhost:1313/`.
- **Patches do Monochrome**: (a) o tema **não renderiza o título do post**
  (`single.html` só tem TOC + conteúdo) — resolvido com `layouts/single.html`
  no repo, que acrescenta título/data/tags; (b) `baseof`/RSS assumem `author`
  como mapa, mas os posts usam string — patchado no clone para usar
  `.Site.Params.author`; (c) `.Site.Language.Locale` não existe no Hugo 0.154 —
  trocado por `.Site.Language.Lang` no clone. **O clone não é versionado**:
  se o tema for escolhido, vendorar com os patches (ou manter overrides).
- Pendências da vitrine Monochrome: home é a **grade de postcards com
  paginação** do tema (não o último post); About ainda **sem o bloco de perfil**;
  decidir se replica os ajustes do coder.
- **Decisão final (2026-12-12):** o Dalton ficou com o **hugo-coder** e só portou
  a paleta de código (Monokai). A `vitrine/hugo-coder` foi **mergeada na
  `master`** (fast-forward até `ae2dd71`), com README documentando Hugo 0.154,
  tema/commit `c83ad86`, os overrides e a paleta. O Monochrome ficou em stash
  (`vitrine/monochrome (WIP)`), não usado.
- **Publicado (2026-12-12):** `hugo` regenerou `docs/` (135 arquivos + assets +
  `docs/2026/`), commitado em **`ee471c6 docs: publica o blog no hugo-coder`** e
  push na `master`; Pages build **concluído** (`status: built`). Site no ar em
  https://daltonmatos.com/ e post em
  `/2026/12/anne-pro-2-no-linux-conectado-pareado-e-sem-digitar/`.
- **Limpeza do `docs/` feita (2026-12-12, `9d6b183`):** `CNAME` passou para
  `static/CNAME`; duas URLs antigas preservadas por `aliases` (yubikey antigo e
  a duplicata com acento); **45 arquivos velhos removidos** (CSS/SCSS/IMG do
  hyde-hyde, `/page/`, `/project/`, tags antigas, duplicata `/ead11423/`,
  `daltonmatos2.pub`, favicon antigo) e o **`static/css/syntax.css` morto**;
  `docs/` de 199 → **155 arquivos**. **Push feito** (`origin/master` =
  `9d6b183`) e Pages **built**: GPG novo e limpeza no ar; as tags velhas,
  `/project/` e a duplicata `/ead11423/` passaram a 404, e os dois aliases
  antigos redirecionam. O build via GitHub Actions virou projeto próprio:
  **`blog-build-github-actions`**.

## Realce de sintaxe (validado 2026-12-12)

- O coder usa **Chroma nativo** (`markup.highlight.noClasses = false`), com
  `_syntax.scss` (claro) e `_syntax_dark.scss` escopado em
  `body.colorscheme-dark`. O `static/css/syntax.css` do repo é **morto** (não é
  referenciado por ninguém) — candidato a remoção.
- Post de teste (draft, `content/posts/teste-syntax-highlight.md`) com Python,
  Go, Rust, Bash, JSON, YAML, SQL, `text` e uma linha longa: **8 blocos
  `.chroma`, 0 tokens `err`**, rolagem horizontal no `pre`. Screenshot:
  `~/Pictures/syntax-highlight-coder.png`.
- Conclusão: dá para publicar trechos de código satisfatoriamente; sem JS/CDN.
- **Gist com fonte minúscula (2026-12-12):** o CSS do embed do GitHub calcula
  fontes em `rem` assumindo root de 16px, mas o coder usa `html { font-size:
  62.5% }` (root 10px) → o gist saía com ~8–10px. Corrigido com
  `assets/css/gist.css` (`font-size: 1.45rem !important` em `.blob-code`/
  `.blob-num`) carregado via `customCSS`; commitado em `2566198`. O gist continua **claro** (embed do
  GitHub força `data-color-mode="light"`); escurecer é um passo opcional.
- **Port da paleta do Monochrome (2026-12-12):** o Monochrome usa **Monokai**
  inline (bg `#272822`, keyword `#f92672`, string `#e6db74`). No coder, gerei
  `hugo gen chromastyles --style=monokai` em `assets/css/syntax-monokai.css`,
  escopei em `body.colorscheme-dark` e carreguei via `params.customCSS`
  (funciona no coder e mantém o resto do tema); commitado em `609a38d`. O
  Monochrome em si ficou de lado (stash da branch `vitrine/monochrome`).

## Limpeza final (2026-12-17)

- **GA/Disqus:** nunca chegaram ao coder — nada em `config.toml` (`services` vazio) nem
  nos layouts do repo; o `_internal/google_analytics.html` do `baseof` do tema só emite
  com `services.googleAnalytics` configurado. O que aparece no site é só herança do
  tema: o seletor CSS `iframe[src*=disqus]` e os partials `analytics/*`, todos
  condicionados a params não usados. **Nada a remover.**
- **Layouts mortos removidos:** `layouts/partials/posts-list.html` (sobra do hyde-hyde,
  sem referência) e `layouts/partials/header/custom.html` (o coder não lê esse path —
  o `Fira Sans` que ele declarava **nunca renderizou**; `docs/` tem zero ocorrências).
- **Shortcodes:** só os custom `gist.html` (12 usos) e `profile.html` (1 uso), ambos
  vivos; os demais (`relref`, `ref`, `highlight`, `youtube`) são nativos.
- **Validação:** `hugo -d /tmp/...` gerou 132 páginas e `diff -rq docs <build>` deu
  **zero diferenças** — a remoção não muda o site. Commitado em **`2fba00f`**
  (`chore: remove layouts mortos do hugo-coder`), 2026-12-18 — **sem push** (a `master`
  está 1 commit à frente de `origin/master`).
- **Sobras locais (gitignored, fora do commit):** `themes/hyde-hyde` (560K, sem `.git`)
  e `themes/hugo-theme-monochrome` (11M) — **apagados em 2026-12-18**; ficou só o
  `themes/hugo-coder` (usado no build).
- **Ponto em aberto:** o override de fonte (Fira Sans) era morto; se o Dalton quiser
  essa fonte, o caminho é `params.customCSS` ou um `head/custom-styles.html`, não o
  `header/custom.html`. O gist claro (embed do GitHub força `data-color-mode="light"`)
  segue como passo opcional (l.168).

## Tarefas

- [x] baseline: Hugo 0.154 (apt) + hyde-hyde master, tema vendorado;
- [x] protótipo na branch `chore/modernizar-hugo`, build local verde;
- [x] validar URLs (30 posts preservados; só a duplicata com acento fica de fora);
- [x] atualizar o README (`hugo server -M`, versão do Hugo, tema vendorado);
- [x] revisar/commitar o baseline — superado: o coder foi mergeado na `master` e publicado (`ee471c6`);
- [x] **vitrine hugo-coder** → escolhida pelo Dalton e publicada;
- [x] outras vitrines (Blowfish, PaperMod…) — descartadas com a decisão final pelo coder;
- [x] realce de sintaxe: Chroma nativo validado (python/go/rust/bash/json/yaml/sql);
- [x] remover o `static/css/syntax.css` morto e o post de teste;
- [x] build/deploy via Actions → transferido para o projeto `blog-build-github-actions`;
- [x] remover analytics/Disqus/shortcodes mortos — nada de GA/Disqus; 2 layouts mortos removidos (2026-12-17);
- [x] publicar: `hugo`, `docs/` commitado e site no ar (`ee471c6`).

## Próximo passo

**Projeto concluído** (2026-12-18, limpeza em `2fba00f`). Opcionais que ficaram em
aberto (não bloqueiam nada): ligar o `Fira Sans` de verdade via `params.customCSS`,
escurecer o embed do gist. O que resta de blog mora em outros planos:

- build/deploy via Actions → `plans/projeto/blog-build-github-actions.md`;
- conteúdo novo → `post-annepro2-bluetooth` e `serie-blog-manifest-tf`;
- `docs/` continua artefato gerado e commitado (qualquer mudança de build precisa regenerá-lo).

## Links

- Repo: `~/src/daltonmatos.com` (GitHub `daltonmatos/daltonmatos.com`)
- Tema: https://github.com/htr3n/hyde-hyde (vendorado no commit `25c8440`)
- Hugo releases: https://github.com/gohugoio/hugo/releases

## Notas

- O projeto do post do Anne Pro 2 (`post-annepro2-bluetooth`) está em outra branch
  (`post/annepro2-bluetooth`); a modernização deve ir numa branch própria para não
  misturar.
- Repo é **clone flat** (p-05: layout `<repo>/main` não aplicado); não normalizar
  sem OK.
- `docs/` é artefato gerado e commitado — qualquer mudança de build precisa
  regenerá-lo.
