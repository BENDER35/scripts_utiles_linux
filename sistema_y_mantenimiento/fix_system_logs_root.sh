#!/usr/bin/env bash
set -euo pipefail

# Script de correcciones de sistema (requiere root) generado tras auditoría de logs.
# Uso: sudo bash fix_system_logs_root.sh

if [[ ${EUID} -ne 0 ]]; then
    echo "ERROR: Este script debe ejecutarse como root (usa: sudo bash $0)." >&2
    exit 1
fi

BACKUP_DIR="/var/backups/log-audit-$(date +%Y%m%d-%H%M%S)"
mkdir -p "${BACKUP_DIR}"
echo "[INFO] Respaldos en: ${BACKUP_DIR}"

# 1. VirtualBox VNC Extension Pack: corregir versión @VBOX_VERSION_STRING_RAW@
VBOX_XML="/usr/lib/virtualbox/ExtensionPacks/VNC/ExtPack.xml"
if [[ -f "${VBOX_XML}" ]] && grep -q "@VBOX_VERSION_STRING_RAW@" "${VBOX_XML}"; then
    VBOX_VER="$(dpkg-query -W -f='${Version}' virtualbox 2>/dev/null | cut -d'-' -f1 || true)"
    if [[ -n "${VBOX_VER}" ]]; then
        cp -a "${VBOX_XML}" "${BACKUP_DIR}/ExtPack.xml.bak"
        sed -i "s/@VBOX_VERSION_STRING_RAW@/${VBOX_VER}/g" "${VBOX_XML}"
        echo "[OK] VirtualBox VNC ExtPack.xml actualizado a versión ${VBOX_VER}"
        VBoxManage list extpacks | grep -E "Pack no\.|Usable:|Why unusable:" || true
    else
        echo "[WARN] No se pudo determinar la versión de virtualbox; se omite ExtPack.xml"
    fi
else
    echo "[SKIP] VirtualBox VNC ExtPack.xml ya está correcto o no existe."
fi

# 2. Apport / whoopsie: limpiar volcados obsoletos en /var/crash que hacen fallar apport-autoreport.service
if compgen -G "/var/crash/*.crash" > /dev/null || compgen -G "/var/crash/*.upload*" > /dev/null; then
    rm -f /var/crash/*.crash /var/crash/*.upload /var/crash/*.uploaded
    systemctl reset-failed apport-autoreport.service || true
    echo "[OK] Limpiados informes obsoletos en /var/crash y restablecido apport-autoreport.service"
else
    echo "[SKIP] No hay volcados pendientes en /var/crash."
fi

# 3. Postfix: corregir propietario de /var/spool/postfix/etc/resolv.conf y evitar que vuelva a cambiar
POSTFIX_RESOLV="/var/spool/postfix/etc/resolv.conf"
if [[ -f "${POSTFIX_RESOLV}" ]]; then
    chown root:root "${POSTFIX_RESOLV}"
    echo "[OK] Propietario corregido a root:root en ${POSTFIX_RESOLV}"
fi

POSTFIX_HOOKS=(
    "/etc/network/if-up.d/postfix"
    "/etc/network/if-down.d/postfix"
    "/etc/resolvconf/update-libc.d/postfix"
    "/etc/ppp/ip-up.d/postfix"
    "/etc/ppp/ip-down.d/postfix"
)
for hook in "${POSTFIX_HOOKS[@]}"; do
    if [[ -f "${hook}" ]] && grep -q "cp -pLu" "${hook}"; then
        cp -a "${hook}" "${BACKUP_DIR}/$(basename "${hook}").$(echo "${hook}" | tr '/' '_').bak"
        sed -i 's/cp -pLu/cp -Lu/g' "${hook}"
        echo "[OK] Eliminada preservación de propietario (-p) en ${hook}"
    fi
done

# 4. spice-vdagent.service: mover StandardError=null de [Install] a [Service] mediante override en /etc/systemd/user
SPICE_USR_UNIT="/usr/lib/systemd/user/spice-vdagent.service"
SPICE_ETC_UNIT="/etc/systemd/user/spice-vdagent.service"
if [[ -f "${SPICE_USR_UNIT}" ]] && grep -A5 '^\[Install\]' "${SPICE_USR_UNIT}" | grep -q '^StandardError='; then
    mkdir -p /etc/systemd/user
    if [[ -f "${SPICE_ETC_UNIT}" ]]; then
        cp -a "${SPICE_ETC_UNIT}" "${BACKUP_DIR}/spice-vdagent.service.bak"
    fi
    cat > "${SPICE_ETC_UNIT}" << 'EOF'
[Unit]
Description=Spice guest session agent
Documentation=man:spice-vdagent(1)
ConditionPathExists=/run/spice-vdagentd/spice-vdagent-sock
PartOf=graphical-session.target
After=graphical-session.target

[Service]
ExecStart=/usr/bin/spice-vdagent -x
StandardError=null

[Install]
WantedBy=graphical-session.target
EOF
    echo "[OK] Creada unidad corregida en ${SPICE_ETC_UNIT}"
fi

# 5. journald: limitar uso máximo en disco (estaba en 1G) y limpiar diarios antiguos
mkdir -p /etc/systemd/journald.conf.d
cat > /etc/systemd/journald.conf.d/99-size-limit.conf << 'EOF'
[Journal]
SystemMaxUse=200M
MaxRetentionSec=2week
EOF
journalctl --vacuum-size=200M
systemctl restart systemd-journald
echo "[OK] journald limitado a 200M / 2 semanas."

# 6. rsyslog: añadir maxsize 50M en /etc/logrotate.d/rsyslog y forzar rotación si syslog supera 50M
RSYSLOG_ROTATE="/etc/logrotate.d/rsyslog"
if [[ -f "${RSYSLOG_ROTATE}" ]] && ! grep -q "maxsize" "${RSYSLOG_ROTATE}"; then
    cp -a "${RSYSLOG_ROTATE}" "${BACKUP_DIR}/logrotate-rsyslog.bak"
    sed -i '/notifempty/a \\tmaxsize 50M' "${RSYSLOG_ROTATE}"
    echo "[OK] Añadido maxsize 50M a ${RSYSLOG_ROTATE}"
fi
if [[ -f /var/log/syslog ]] && [[ $(stat -c%s /var/log/syslog) -gt 52428800 ]]; then
    logrotate -f "${RSYSLOG_ROTATE}" || true
    echo "[OK] Rotado /var/log/syslog por superar 50 MB."
fi

# 7. APT / software-properties-gtk: corregir permisos 0664 en google-earth-pro.sources y comprobar APT/dpkg
GE_SRC="/etc/apt/sources.list.d/google-earth-pro.sources"
if [[ -f "${GE_SRC}" ]]; then
    chmod 644 "${GE_SRC}"
    echo "[OK] Permisos corregidos a 0644 en ${GE_SRC}"
fi

echo "[INFO] Verificando estado de dpkg y apt..."
dpkg --audit
apt-get check

# 8. Diagnóstico solo-lectura de ficheros restringidos a root (boot.log y grub.cfg)
echo "[INFO] Revisando /var/log/boot.log (errores/fallos recientes):"
if [[ -f /var/log/boot.log ]]; then
    grep -iE "fail|error|warn" /var/log/boot.log | tail -n 30 || echo "  (Sin líneas con fail/error/warn en /var/log/boot.log)"
fi

echo "[INFO] Validando sintaxis de /boot/grub/grub.cfg:"
if [[ -f /boot/grub/grub.cfg ]] && command -v grub-script-check >/dev/null 2>&1; then
    grub-script-check /boot/grub/grub.cfg && echo "[OK] grub.cfg sintaxis válida."
fi

echo "[FIN] Correcciones aplicadas. Se recomienda reiniciar o cerrar sesión para validar systemd de usuario."
