---
name: ssh-agents-do-chaveiro
description: Desligar os agentes SSH do chaveiro (gcr-ssh-agent e gnome-keyring --components=ssh) para deixar só o gpg-agent dono do SSH.
type: idea
cards: []
repos: []
tags: [gnupg, ssh, gnome-keyring, gcr, yubikey, sessao]
updated: 2026-12-14
---

# Só o `gpg-agent` como agente SSH

## O que é

Na sessão há **três** agentes SSH vivos, e o `SSH_AUTH_SOCK` varia conforme de onde o processo
nasceu:

| socket | quem serve | origem |
|---|---|---|
| `/run/user/$UID/keyring/ssh` | `gnome-keyring-daemon --components=ssh` | autostart `/etc/xdg/autostart/gnome-keyring-ssh.desktop` (é ele que exporta o `SSH_AUTH_SOCK`) |
| `/run/user/$UID/gcr/ssh` | `gcr-ssh-agent` (pacote `gcr4`) | unit `gcr-ssh-agent.socket`, **ligada por padrão** |
| `/run/user/$UID/gnupg/S.gpg-agent.ssh` | `gpg-agent` | o único que tem a chave (no **cartão**) |

Os dois primeiros existem para servir chaves SSH guardadas no **chaveiro** do GNOME — que não é o
caso aqui: a chave está no **YubiKey**, via `gpg-agent`. Resultado: loteria — às vezes o SSH pede
o PIN do cartão, às vezes "não acha a chave".

## Por que pode valer

- Tira a loteria de qual agente atende o SSH — e o ruído que ela gera no diagnóstico de
  problemas de SSH/GPG.
- Menos um prompt possível (de chaveiro) se metendo no meio de operações com o cartão.

## Como fazer

```sh
systemctl --user mask gcr-ssh-agent.socket

# desligar o autostart do keyring-ssh (jeito canônico):
cp /etc/xdg/autostart/gnome-keyring-ssh.desktop ~/.config/autostart/
printf 'X-GNOME-Autostart-enabled=false\nHidden=true\n' >> ~/.config/autostart/gnome-keyring-ssh.desktop
```

Alternativa (mais explícita, sem mexer em autostart): fixar
`SSH_AUTH_SOCK=/run/user/$UID/gnupg/S.gpg-agent.ssh` no `~/.config/regolith3/i3/env` — que a unit
da sessão já lê (`EnvironmentFile=`).

**Conferir depois:** `ss -xlp | grep -E 'keyring|gcr|gnupg'` deve mostrar **só** o
`S.gpg-agent.ssh`, e `ssh-add -l` deve listar **só** a chave do cartão.

## Gatilho para retomar

Quando um SSH "não achar a chave" (ou pedir senha de chaveiro) sem motivo — ou na próxima vez que
eu for mexer em agente/SSH. O detalhe também está no runbook, §9 → "Cartão (YubiKey) / GPG".
