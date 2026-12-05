#!/usr/bin/env bash
# Script de corrección de errores y advertencias detectados en logs del sistema
# Ejecutar como root: sudo bash corregir_errores_root.sh

set -euo pipefail

if [[ "${EUID}" -ne 0 ]]; then
    echo "Error: este script debe ejecutarse como root (usa: sudo bash $0)." >&2
    exit 1
fi

BACKUP_SUFFIX=".bak.$(date +%Y%m%d_%H%M%S)"

echo "=== [1/6] Limpiando volcados antiguos en /var/crash y reiniciando apport-autoreport ==="
# whoopsie-upload-all falla con timeout (exit 2) y tarda ~30s por volcados antiguos/grandes
rm -f /var/crash/*.crash /var/crash/*.upload /var/crash/*.uploaded
systemctl reset-failed apport-autoreport.service || true
echo "OK: /var/crash limpiado y estado fallido de apport-autoreport.service restablecido."

echo "=== [2/6] Corrigiendo PIDFile legado en /etc/systemd/system/anydesk.service ==="
ANYDESK_UNIT="/etc/systemd/system/anydesk.service"
if [[ -f "${ANYDESK_UNIT}" ]] && grep -q '^PIDFile=/var/run/anydesk\.pid$' "${ANYDESK_UNIT}"; then
    cp -a "${ANYDESK_UNIT}" "${ANYDESK_UNIT}${BACKUP_SUFFIX}"
    sed -i 's|^PIDFile=/var/run/anydesk\.pid$|PIDFile=/run/anydesk.pid|' "${ANYDESK_UNIT}"
    systemctl daemon-reload
    echo "OK: PIDFile actualizado a /run/anydesk.pid (respaldo en ${ANYDESK_UNIT}${BACKUP_SUFFIX})."
else
    echo "INFO: ${ANYDESK_UNIT} no requiere cambios."
fi

echo "=== [3/6] Eliminando regla udev duplicada (22d9) en /etc/udev/rules.d/51-android.rules ==="
ANDROID_RULES="/etc/udev/rules.d/51-android.rules"
if [[ -f "${ANDROID_RULES}" ]] && [[ "$(grep -c 'ATTR{idVendor}=="22d9"' "${ANDROID_RULES}")" -gt 1 ]]; then
    cp -a "${ANDROID_RULES}" "${ANDROID_RULES}${BACKUP_SUFFIX}"
    awk '
        /# Realme/ { skip_next = 1; next }
        skip_next && /ATTR\{idVendor\}=="22d9"/ { skip_next = 0; next }
        /# Oppo/ { print "# Oppo / Realme"; next }
        { skip_next = 0; print }
    ' "${ANDROID_RULES}${BACKUP_SUFFIX}" > "${ANDROID_RULES}"
    udevadm control --reload-rules
    udevadm trigger --subsystem-match=usb || true
    echo "OK: Regla duplicada 22d9 consolidada y udev recargado (respaldo en ${ANDROID_RULES}${BACKUP_SUFFIX})."
else
    echo "INFO: ${ANDROID_RULES} no requiere cambios."
fi

echo "=== [4/6] Verificando integridad de dpkg y apt ==="
dpkg --configure -a
apt-get -f install -y
apt-get check
echo "OK: dpkg y apt verificados sin paquetes rotos."

echo "=== [5/6] Reparando repositorio system de Flatpak ==="
if command -v flatpak >/dev/null 2>&1; then
    flatpak repair --system
    echo "OK: flatpak repair --system completado."
else
    echo "INFO: flatpak no instalado, omitiendo."
fi

echo "=== [6/6] Actualizando initramfs y configuración de GRUB ==="
update-initramfs -u -k all
update-grub
echo "OK: initramfs y GRUB actualizados."

echo ""
echo "Todas las correcciones root se han ejecutado correctamente."
echo "Puedes verificar el estado de systemd con: systemctl --failed"
