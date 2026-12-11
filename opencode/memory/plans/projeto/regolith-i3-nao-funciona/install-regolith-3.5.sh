#!/usr/bin/env bash
# Instala o Regolith 3.5 (sessão X11 / i3) no Ubuntu 26.04 "resolute".
# Fonte: https://regolith-desktop.com/docs/using-regolith/install/
set -euo pipefail

echo "==> [1/4] chave GPG do repositório Regolith"
wget -qO - https://archive.regolith-desktop.com/regolith.key \
  | gpg --dearmor \
  | sudo tee /usr/share/keyrings/regolith-archive-keyring.gpg > /dev/null

echo "==> [2/4] source apt (deb822): stable resolute v3.5"
sudo tee /etc/apt/sources.list.d/regolith.sources > /dev/null <<'EOF'
Types: deb
URIs: https://archive.regolith-desktop.com/ubuntu/stable
Suites: resolute
Components: v3.5
Architectures: amd64
Signed-By: /usr/share/keyrings/regolith-archive-keyring.gpg
EOF

echo "==> [3/4] apt update"
sudo apt update

echo "==> [4/4] instalando regolith-desktop (X11) + look dracula + utilitários"
sudo apt install -y \
  regolith-desktop \
  regolith-session-flashback \
  regolith-look-dracula \
  regolith-control-center \
  regolith-i3-control-center-regolith \
  xdg-desktop-portal-regolith-x11-config \
  gnome-screenshot \
  maim \
  xbacklight

echo
echo "==> Pronto. Sessões X11 agora instaladas:"
ls -l /usr/share/xsessions/ || true
echo
echo "Faça logout e escolha 'Regolith on X11' na engrenagem do GDM."
echo "(ou: sudo systemctl restart gdm3)"
