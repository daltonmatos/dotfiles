---
name: annepro2-bluetooth-linux
description: Pareamento do Anne Pro 2 no Linux (interativo com confirmação; NoInputNoOutput em aberto) e o HID via BLE.
type: knowledge
cards: []
repos: [dotfiles]
tags: [bluetooth, teclado, linux, bluez, hid, annepro2]
visibility: public
updated: 2026-12-12
---

# Anne Pro 2 no Linux (Bluetooth)

## Pareamento — o que funciona

A receita que **funcionou** (2026-12-12, kernel -44, perfil 1) é o `bluetoothctl`
**interativo**, respondendo ao prompt de confirmação:

```text
bluetoothctl
power on
pairable on
agent NoInputNoOutput        # ou o default (KeyboardDisplay); ver abaixo
default-agent
scan on                      # teclado em BT + Fn+1/2/3 até piscar rápido
scan off
pair <MAC>                   # << aqui aparece "Confirm passkey ... (yes/no):" -> yes
trust <MAC>
connect <MAC>
```

- **O que se sabe:** o pareamento que funcionou foi **interativo** e mostrou a
  pergunta `Confirm passkey ... (yes/no):` — ou seja, o agente tinha IO (o
  default do `bluetoothctl`, `KeyboardDisplay`/`DisplayYesNo`). O "yes" deixa o
  link autenticado e o HOGP lê os atributos.
- **O que falhou:** os pareamentos **por script**
  (`... | bluetoothctl` com `pair`) — marcavam `Paired/Bonded: yes`, mas as
  leituras GATT davam `Request attribute has encountered an unlikely error` e o
  kernel rejeitava o descritor (`hid-generic -22`).
- **Em aberto (não descartar):** o **`NoInputNoOutput`** pode ser fator por si
  (just-works sem autenticação) ou pode ser só o efeito de rodar por script sem
  responder ao prompt. A tentativa que funcionou não usou o
  `NoInputNoOutput` de forma comprovada. Manter os dois no radar até um teste
  controlado: parear interativo **com** `NoInputNoOutput` e ver se o HID sobe.
- `scan` de verdade: `bluetoothctl --timeout N scan on` (com `timeout N bluetoothctl
  scan on` o processo sai no EOF do stdin e a descoberta mal começa). Se a
  descoberta parar de ver devices, `power off`/`power on` no adaptador.
- Perfis: **Fn+1/2/3** selecionam o host; cada perfil guarda o seu bond (1 =
  máquina pessoal, 2 = trabalho). Para reparear, o gesto de pairing (piscar
  rápido) **substitui** o bond daquele perfil.
- O cabo plugado mantém o teclado em modo USB: para parear/ligar por BT, **tire o
  cabo**.
- Perfis: **Fn+1/2/3** selecionam o host; cada perfil guarda o seu bond (1 = máquina
  pessoal, 2 = trabalho). Para reparear, o gesto de pairing (piscar rápido) **substitui**
  o bond daquele perfil.
- O cabo plugado mantém o teclado em modo USB: para parear/ligar por BT, **tire o cabo**.

## Sintoma quando o pareamento sai sem autenticação (2026-12-12)

Com um bond *just-works* (sem a confirmação), o BlueZ conecta e resolve os serviços
(`ServicesResolved: true`), mas **nenhum input `Bus=0005` aparece** e o kernel acusa:

```
hid-generic 0005:000D:F0E0.*: unbalanced collection at end of report description
# ou
hid-generic 0005:000D:F0E0.*: item fetching failed at offset 65/66
hid-generic ...: probe with driver hid-generic failed with error -22
```

Com o pareamento **confirmado** (manual), o HID sobe e o teclado funciona — no -44
e, depois de bootar nele, **também no -48** com o mesmo bond (o bond é do host, não
do kernel). O sintoma acima era do bond sem autenticação, **não** do kernel. O
corte em 65/66 era a leitura GATT falhando por falta de autenticação (o teclado
declara MTU 23).

Resolução (2026-12-12): kernel **7.0.0-48** com `hid-generic 0005:000D:F0E0.0008:
input,hidraw3: BLUETOOTH HID v1.10 Keyboard [AnnePro2]` e `Bus=0005` presente;
`uname -r` = 7.0.0-48. Depois de conectar, **`trust <MAC>`** (sem ele o
`Trusted: no` impede o auto-reconnect no próximo boot).

## Diagnóstico

```sh
busctl get-property org.bluez /org/bluez/hci0/dev_<MAC> org.bluez.Device1 Connected
busctl get-property org.bluez /org/bluez/hci0/dev_<MAC> org.bluez.Device1 ServicesResolved
awk '/^I: Bus=0005/{f=1} f&&/^N:/{print; f=0}' /proc/bus/input/devices
journalctl -k --since '5 minutes ago' | grep -iE 'hid-generic|anne'
journalctl -u bluetooth --since '5 minutes ago'   # erros ATT do hog-lib
```

## Em aberto (2026-12-12)

- **kernel descartado**: o -48 funciona com o bond autenticado. Não há regressão
  de kernel nem motivo para fixar o -44.
- **`NoInputNoOutput` × script**: esse é o único ponto aberto. O pareamento que
  funcionou foi interativo (default `KeyboardDisplay`, com "Confirm passkey
  (yes/no): yes"); o que falhou era script (`... | bluetoothctl pair`) — não se
  sabe se pela falta de confirmação ou pelo agente em si. Teste controlado
  opcional: parear **interativo com `agent NoInputNoOutput`** e ver se o HID sobe.
