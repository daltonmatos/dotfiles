# Rascunho de issue upstream (regolith-linux/regolith-desktop)

Status: **rascunho, NÃO postado** (o Dalton pediu para guardar para depois, 2026-12-14).
Repo alvo: `regolith-linux/regolith-desktop` (issue tracker). Conferido em 2026-12-14:
nenhuma das 27 issues abertas cobre isso.

## Título

```
X11 session exits ~2s after login on Ubuntu 24.04 (noble)
```

## Corpo

```md
## Environment

- Ubuntu **24.04.5 LTS (noble)**, X11
- `gnome-session-bin` **46.0-1ubuntu4**, `i3-wm` **4.23**, `picom` 11.2.4
- Regolith from the `noble v3.5` component of the archive — and, as a test, also
  `noble v3.4` (same result)
- `regolith-session-flashback` 1.3.1 / 1.2.0-1ubuntu1, `regolith-session-common` likewise

## What happens

Logging into the **Regolith / X11** session never settles. The session comes up
completely — `gnome-session-x11-services-ready.target` is reached and
`gnome-session-binary` logs `Entering running state` — and then **~2 s later the
session is torn down** and I end up back at GDM.

With the stock `regolith-x11.service` (`Restart=always`) this becomes an **infinite
loop**: the service restarts every ~6.4 s (`NRestarts` climbing into the dozens), and
each cycle kills the whole session cgroup (i3, polybar, picom, `gnome-flashback`,
`nm-applet`, …) — very visible on screen, the bar disappears and comes back.

The interesting part: **no stop job is ever logged for the session units**. There is no
`Stopping regolith-x11.service`, and no `systemctl`/D-Bus `StopUnit` (I monitored the
session bus). What does appear is:

    Started regolith-x11.service - Regolith Session for i3.
    gnome-session.target - GNOME Session is inactive.          <-- ~2s later, no "Stopping" line
    regolith-x11.service: State 'stop-sigterm' timed out. Killing.
    regolith-x11.service: Main process exited, code=killed, status=9/KILL
    regolith-x11.service: Failed with result 'timeout'
    regolith-x11.service: Triggering OnFailure= dependencies.

So `gnome-session.target` goes inactive first (with no stop job), and
`regolith-x11.service` — `PartOf=`/`BindsTo=` the session targets — is stopped as a
consequence. It never exits on SIGTERM within `TimeoutStopSec=5`, so systemd SIGKILLs
the cgroup.

## Ruled out, with evidence

- **The X11 stack, i3 and gnome-session themselves**: on the *same* machine the
  **GNOME/X11** session and a **plain i3** session (`i3.desktop`) are stable, with no
  restarts. Only the Regolith session is affected.
- **The Regolith version**: downgrading every Regolith package to `noble v3.4`
  (including `regolith-session-flashback` 1.2.0) fails **identically**.
- **The leader FIFO / `gnome-session-monitor.service`**: same failure with the unit
  masked, no monitor process alive, and the stale
  `$XDG_RUNTIME_DIR/gnome-session-leader-fifo` removed.
- **`--disable-acceleration-check`**: a valid (hidden) option of `gnome-session-binary`,
  not a parse error.
- **Third-party user services** (a corporate endpoint agent): it restarts in the GNOME
  session too, which stays up.
- **`~/.Xresources`**: the only errors there (a `#` used as a comment) were fixed, and
  the behaviour is unchanged.

## Root cause (found with `strace` on the session leader)

`strace` on the leader (the `gnome-session-binary` that the DM spawns) shows it
**blocks on the leader FIFO and never returns**:

    mknodat(AT_FDCWD, "/run/user/1001/gnome-session-leader-fifo", S_IFIFO|0666) = -1 EEXIST (File exists)
    openat(AT_FDCWD, "/run/user/1001/gnome-session-leader-fifo", O_WRONLY|O_CLOEXEC) = ? ERESTARTSYS
    --- SIGHUP {si_signo=SIGHUP, si_code=SI_KERNEL} ---
    +++ killed by SIGHUP +++

Opening a FIFO for **writing** blocks until a **reader** opens it. The reader is
`gnome-session-ctl --monitor`, started by `gnome-session-monitor.service` — and in the
Regolith session that unit **never starts**: the journal has no `Starting
gnome-session-monitor.service` for that session at all, **even with the unit
unmasked**. The leader stays blocked for ~10 s and is then killed by SIGHUP, which
ends the session.

My hypothesis for the deadlock: the session manager starts the monitor only once the
leader has reported itself ready, and the leader cannot get there because it is already
blocked opening the FIFO. On the GNOME session the same binary works — most likely
because a monitor left over from a previous session is still holding the FIFO open for
reading (in the journal, that session's `gnome-session-monitor` never stops).

## Question

1. Is `gnome-session-monitor.service` supposed to be started by the session manager?
   If so, what makes it start in the GNOME session but not in the Regolith one?
2. Is the leader FIFO path (`$XDG_RUNTIME_DIR/gnome-session-leader-fifo`) supposed to be
   per-user and shared between sessions? The leader only creates it (`mknodat` → EEXIST
   because it survived a previous session) — is a stale FIFO from a previous session
   expected to be harmless?
3. Is the systemd session model used by `regolith-session-flashback` — `Type=notify` +
   `NotifyAccess=all` + `Restart=always`, with `regolith-x11` in the `RequiredComponents`
   of `regolith-x11.session` — supported on **gnome-session 46** (Ubuntu 24.04)?

The 3.5 units mention gnome-session 48/49 (and `regolith-x11-failed.service` branches on
whether `gnome-session-failed.target` is loaded), which makes me suspect the session
machinery targets a newer gnome-session.

Happy to run any further diagnostic you suggest and report back.
```

## Sanitização (conferida)

Sem hostname, sem endereço MAC, sem nomes de outras pessoas (apareceram caminhos
`/home/<outro-usuario>` nos logs — deixados de fora) e sem identificar a empresa. Só
produto e versão.
