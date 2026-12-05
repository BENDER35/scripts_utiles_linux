#!/usr/bin/env bash
set -euo pipefail

# Comprobar que se ejecuta como root (o con sudo)
if [[ "${EUID}" -ne 0 ]]; then
  echo "Ejecutando con sudo..."
  exec sudo -E bash "$0" "$@"
fi

TARGET_USER="${SUDO_USER:-bender}"
TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6 || true)"

echo "=== 1. Actualizar paquetes npm y nodejs del sistema (APT) ==="
apt-get update
apt-get install --only-upgrade -y nodejs npm

echo "=== 2. Actualizar paquetes globales de npm en /usr/local ==="
# Se usa explícitamente /usr/bin/npm con --prefix /usr/local para no mezclar con Linuxbrew/nvm
if [[ -d /usr/local/lib/node_modules ]]; then
  /usr/bin/npm update -g --prefix /usr/local || true
fi

echo "=== 3. Asegurar permisos de usuario en cachés y directorios locales ==="
if [[ -n "$TARGET_HOME" ]]; then
  for dir in "$TARGET_HOME/.npm" "$TARGET_HOME/.bun" "$TARGET_HOME/.config/nvm"; do
    if [[ -d "$dir" ]]; then
      chown -R "$TARGET_USER:$TARGET_USER" "$dir"
    fi
  done
fi

echo "=== 4. Verificación final ==="
echo -n "npm sistema (/usr/bin/npm): "
/usr/bin/npm --version || true
echo -n "node sistema (/usr/bin/node): "
/usr/bin/node --version || true
echo "Paquetes en /usr/local/lib/node_modules:"
/usr/bin/npm list -g --depth=0 --prefix /usr/local || true

echo ""
echo "Correcciones completadas."
