---
name: systemctl-stopping-e-sessao-x11
description: Post sobre como um `systemctl` chamado dentro do cgroup de uma unit `Type=notify` + `NotifyAccess=all` derruba a sessão gráfica inteira — e o método de depuração.
type: idea
cards: []
repos: []
tags: [blog, systemd, notify, x11, i3, depuracao]
updated: 2026-12-14
---

# Quando um `systemctl` derruba a sua sessão gráfica

## O que é

Post sobre uma investigação que terminou numa causa raiz surpreendente: uma sessão X11
(i3 sobre `systemd --user`) caía em laço, e o culpado **não** era nada do que parecia.

O mecanismo, que dá um post curto e fechado:

- a unit da sessão é **`Type=notify` com `NotifyAccess=all`** → o systemd aceita mensagem de
  **qualquer** processo do cgroup da unit, pelo `NOTIFY_SOCKET`;
- **`systemctl` é um cliente de notify**: toda invocação se anuncia ao gerenciador —
  `BARRIER=1` na entrada e **`STOPPING=1` + `EXIT_STATUS=<n>` na saída** (o literal
  `EXIT_STATUS=%i` está no binário dele);
- então um `systemctl` qualquer rodado **dentro** do cgroup da sessão (por exemplo, um módulo
  de barra que checa `systemctl is-active <serviço>`) faz o systemd concluir que **a unit
  está parando** → **derruba a sessão inteira** (i3, compositor, barra);
- com `Restart=always`, isso vira um laço de poucos segundos.

O detalhe que fecha a história: o **i3 limpa o `NOTIFY_SOCKET` do próprio ambiente**
(proteção dele — o literal está no binário) — mas **depois** de rodar os `exec`/`exec_always`
iniciais. Então só o que sobe **na janela de startup** herda a variável. É por isso que o
mesmo comando rodado à mão, minutos depois, **nunca** derrubava nada.

## Por que pode valer

- Caso **curto e reproduzível**: uma unit `Type=notify`+`NotifyAccess=all` que só roda o
  binário suspeito morre em 5 s; o mesmo binário, sem o ambiente do socket, fica de pé.
- A depuração tem truques reaproveitáveis:
  - **socket de notify falso** (um `AF_UNIX` meu) — dá para estudar o comportamento **sem**
    encostar no systemd de verdade;
  - `SO_PASSCRED` para receber o **PID do emissor** de cada mensagem;
  - `strace -f -e trace=execve,sendmsg` para casar cada mensagem com o **binário** que a mandou;
  - `systemctl --user log-level debug` para o próprio systemd nomear quem mandou
    (`Got notification message from PID … (STOPPING=1)`).
- A lição vale além do i3: qualquer processo que rode dentro do cgroup de uma unit
  `Type=notify`+`NotifyAccess=all` e chame uma ferramenta que fale notify pode derrubá-la.
- Tem um contraponto bom de contar: o "remédio óbvio" na unit (`NotifyAccess=main`) **piora** —
  o systemd passa a tratar o notify estranho como **erro de protocolo** e **falha a unit**
  (`Result=protocol`). Ou seja: não há correção limpa do lado da unit.

## Pontos em aberto

- **Onde fica a "culpa" para um report upstream?** O `systemctl` anunciar `STOPPING=1` em
  toda invocação é surpreendente; o `NotifyAccess=all` da unit é o facilitador. Vale um
  parágrafo discutindo os dois lados (e o que o systemd documenta).
- Contar o caminho até chegar lá, com os **falsos positivos** — que é onde mora a graça:
  versão do desktop, agente corporativo, kernel/GPU, "espera a sessão assentar" (10 s, 61 s)
  e até a barra em si (que era **vítima**, não causa).
- Mostrar os dois artefatos mínimos: a **unit de teste** (5 linhas) e o **sniffer** do socket
  falso (poucas linhas de Python).
- Fechar com o "como consertar" em cada camada: no lado do app (não deixar o `NOTIFY_SOCKET`
  vazar para os filhos), no lado do i3 (a limpeza que ele já faz) e no lado do systemd.

## Gatilho para retomar

Quando bater vontade de escrever — o material (reprodução mínima + método de depuração + a
história dos falsos positivos) já está todo levantado.
