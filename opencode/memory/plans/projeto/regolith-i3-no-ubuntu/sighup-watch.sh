#!/bin/sh
# Captura **quem envia SIGHUP** — o sinal que mata a sessão (11ª rodada do plano).
#
# O `strace` mostrou o líder recebendo SIGHUP de um processo root. Este probe diz
# o nome e o PID do remetente. Filtra só SIGHUP (sinal 1) para não inundar o log.
# Serviço transitório de sistema (root); some no reboot. Parar: systemctl stop sighup-watch
D=/home/dalton.barreto/regolith-debug
mkdir -p "$D"
exec bpftrace -e 'tracepoint:syscalls:sys_enter_kill /args.sig == 1/ { printf("%s pid=%d -> pid %d\n", comm, pid, args.pid); }
tracepoint:syscalls:sys_enter_tgkill /args.sig == 1/ { printf("%s pid=%d -> tgid %d pid %d\n", comm, pid, args.tgid, args.pid); }
tracepoint:syscalls:sys_enter_tkill /args.sig == 1/ { printf("%s pid=%d -> pid %d (tkill)\n", comm, pid, args.pid); }' >"$D/sighup-sender.log" 2>&1
