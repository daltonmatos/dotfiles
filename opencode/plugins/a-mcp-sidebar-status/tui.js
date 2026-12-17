// mcp-sidebar-status — seção MCP da sidebar ordenada por status.
//
// Substitui o plugin embutido `opencode.sidebar.mcp` (desabilitado no cli.json):
// mesma renderização (bolinha por status, nome, rótulo do status, contagem de
// ativos/erros e colapsar/expandir), mas ordenando os servidores por status —
// connected → pending → needs_auth → failed → disabled — e, dentro do mesmo
// status, por nome.
//
// Fonte versionada em ~/.dotfiles/opencode/plugins/a-mcp-sidebar-status/ ;
// ~/.config/opencode/plugins/a-mcp-sidebar-status/ é um diretório REAL com os
// arquivos linkados um a um (`package.json` e `tui.js`, via dotbot em
// install.conf.yaml). Symlink no diretório do plugin quebra a resolução do
// `@opentui/solid` no loader local — não trocar por link de diretório.
// A ativação/desativação fica em cli.json → plugins.
//
// O prefixo `a-` não é decorativo: o auto-discovery dos plugins ordena os
// diretórios por nome e registra os slots (`append`) nessa ordem; com ele, este
// plugin registra antes dos demais plugins da sidebar e a seção MCP fica acima
// deles, como o bloco embutido ficava. O `name` do package.json casa com o nome
// do diretório.
//
// OPENCODE_MCP_SIDEBAR_HIDDEN: nomes de MCPs que nunca aparecem na seção
// (separados por vírgula ou espaço). O valor é específico da máquina e fica
// fora do dotfiles; a env é lida no setup, então mudanças valem num novo TUI.

import { createElement, insert, setProp } from "@opentui/solid";
import { createSignal } from "solid-js";

const HIDDEN_ENV = "OPENCODE_MCP_SIDEBAR_HIDDEN";
const STATUS_ORDER = ["connected", "pending", "needs_auth", "failed", "disabled"];
const STATUS_LABEL = {
  connected: "Connected",
  pending: "Connecting",
  failed: "Error",
  disabled: "Disabled",
  needs_auth: "Sign in",
};

function statusRank(status) {
  const index = STATUS_ORDER.indexOf(status);
  return index === -1 ? STATUS_ORDER.length : index;
}

function sortServers(servers) {
  return [...servers].sort((a, b) => {
    const byStatus = statusRank(a?.status?.status) - statusRank(b?.status?.status);
    if (byStatus !== 0) return byStatus;
    return String(a?.name ?? "").localeCompare(String(b?.name ?? ""));
  });
}

// --- UI primitives (mesmo padrão dos outros plugins TUI) ---
function el(tag, props, children = []) {
  const node = createElement(tag);
  for (const [key, value] of Object.entries(props ?? {})) {
    if (value !== undefined) setProp(node, key, value);
  }
  for (const child of children) {
    if (child == null || child === false) continue;
    insert(node, child);
  }
  return node;
}
function bx(props, children) { return el("box", props, children); }
function txt(props, children) { return el("text", props, children); }

function parseHidden(value) {
  return new Set(
    String(value ?? "")
      .split(/[\s,]+/)
      .map((name) => name.trim())
      .filter(Boolean)
  );
}

function statusColor(theme, status) {
  if (status === "connected") return theme.text.feedback.success.base;
  if (status === "failed") return theme.text.feedback.error.base;
  if (status === "disabled") return theme.text.muted;
  if (status === "needs_auth") return theme.text.feedback.warning.base;
  return theme.text.muted;
}

function setup(context) {
  const [version, setVersion] = createSignal(0);
  const bump = () => setVersion((v) => v + 1);
  const hidden = parseHidden(process.env[HIDDEN_ENV]);
  const [view, setView] = context.storage.store("view", { initial: { open: true } });

  const toggle = () => {
    try {
      const result = setView((draft) => { draft.open = !draft.open; });
      if (result && typeof result.catch === "function") {
        result.catch((e) => console.error("Failed to persist MCP sidebar state", e));
      }
    } catch (e) {
      console.error("Failed to persist MCP sidebar state", e);
    }
  };

  const openMcpsDialog = () => {
    try {
      context.keymap.dispatch("mcp.list");
    } catch {
      context.ui.toast.show({ message: "Rode /mcps para ver os servidores MCP", variant: "info" });
    }
  };

  const stopAll = context.data.listen((event) => {
    const type = event?.type ?? event?.details?.type;
    if (typeof type === "string" && (type.startsWith("mcp.") || type.startsWith("config."))) bump();
  });

  const unregister = context.ui.slot({
    append: "sidebar.content",
    render: (props) => {
      const sessionID = props?.sessionID;
      return bx({ width: "100%", flexDirection: "column" }, [() => {
        version();
        const theme = context.theme;
        const session = sessionID ? context.data.session.get(sessionID) : undefined;
        const location = session?.location ?? context.location ?? context.data.location.default();
        const allServers = context.data.location.mcp.server.list(location) ?? [];
        const servers = sortServers(allServers.filter((server) => !hidden.has(server.name)));
        if (servers.length === 0) return null;

        const active = servers.filter((s) => s.status?.status === "connected").length;
        const errors = servers.filter((s) => {
          const status = s.status?.status;
          return status === "failed" || status === "needs_auth";
        }).length;
        const open = servers.length <= 2 || view.open;

        const headerChildren = [];
        if (servers.length > 2) {
          headerChildren.push(txt({ fg: theme.text.base }, [view.open ? "▼" : "▶"]));
        }
        headerChildren.push(txt({ fg: theme.text.base }, [el("b", {}, ["MCP"])]));
        if (!view.open) {
          const suffix = errors > 0 ? `, ${errors} error${errors > 1 ? "s" : ""}` : "";
          headerChildren.push(txt({ fg: theme.text.muted }, [`(${active} active${suffix})`]));
        }
        const header = bx(
          { flexDirection: "row", gap: 1, onMouseDown: () => { if (servers.length > 2) toggle(); } },
          headerChildren
        );

        const rows = [];
        if (open) {
          for (const server of servers) {
            const status = server.status?.status;
            const bulletColor = statusColor(theme, status);
            const nameColor = status === "failed" ? theme.text.feedback.error.base : theme.text.base;
            const labelColor = status === "failed" ? theme.text.feedback.error.base : theme.text.muted;
            const label = STATUS_LABEL[status] ?? status ?? "";
            rows.push(bx(
              { flexDirection: "row", gap: 1, minWidth: 0, onMouseUp: openMcpsDialog },
              [
                txt({ fg: bulletColor, flexShrink: 0 }, ["•"]),
                txt(
                  { wrapMode: "none", truncate: true, flexGrow: 1, flexShrink: 1, minWidth: 0, fg: nameColor },
                  [el("b", {}, [server.name])]
                ),
                txt({ wrapMode: "none", flexShrink: 0, fg: labelColor }, [label]),
              ]
            ));
          }
        }

        return bx({ width: "100%", flexDirection: "column" }, [header, ...rows]);
      }]);
    },
  });

  return () => {
    try { stopAll(); } catch {}
    try { if (typeof unregister === "function") unregister(); } catch {}
  };
}

export default {
  id: "mcp-sidebar-status",
  setup,
};
