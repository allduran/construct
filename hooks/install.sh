#!/usr/bin/env bash
# construct — hook de instalación: lo que no son paquetes
# (servicios, grupos, carpetas de estado…). Se ejecuta desde la carpeta del shell.
set -euo pipefail

# Cursor Construct: enlace a ~/.local/share/icons (se actualiza solo con el repo)
shell_dir="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$HOME/.local/share/icons"
ln -sfn "$shell_dir/assets/cursors/Construct" "$HOME/.local/share/icons/Construct"

# Límite de carga de la batería: necesita una regla udev (root). Solo se avisa.
if ls /sys/class/power_supply/BAT*/charge_control_end_threshold >/dev/null 2>&1 \
    && [ ! -f /etc/udev/rules.d/90-construct-battery.rules ]; then
    echo "construct: para el límite de carga de la batería, ejecuta una vez:"
    echo "  sudo install -m 644 '$shell_dir/hooks/90-construct-battery.rules' /etc/udev/rules.d/"
    echo "  sudo udevadm control --reload && sudo udevadm trigger --subsystem-match=power_supply"
fi

echo "construct: install ok"

# construct dibuja el fondo: fuera otros gestores de fondo
for p in hyprpaper swww-daemon swaybg; do
    systemctl --user disable --now "$p.service" 2>/dev/null || true
    pkill -x "$p" 2>/dev/null || true
done