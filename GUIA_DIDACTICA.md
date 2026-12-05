# Guía Didáctica: Administración, Mantenimiento y Reparación de Linux
# Didactic Guide: Linux Administration, Maintenance & Troubleshooting

Esta guía didáctica explica paso a paso los fundamentos teóricos, los diagnósticos prácticos y las soluciones técnicas implementadas en los scripts organizados en `scripts_reparacion/`.

This educational manual breaks down the theoretical foundations, diagnostic workflows, and technical solutions implemented within the `scripts_reparacion/` repository.

---

## Índice / Table of Contents
1. [Módulo 1: Gestión de Paquetes (DPKG, APT y Pacstall) / Package Management](#módulo-1-gestión-de-paquetes-dpkg-apt-y-pacstall--package-management)
2. [Módulo 2: Subsistema de Arranque, Núcleo y Servicios / Boot Subsystem, Kernel & Services](#módulo-2-subsistema-de-arranque-núcleo-y-servicios--boot-subsystem-kernel--services)
3. [Módulo 3: Memoria Virtual y Swap / Virtual Memory & Swap](#módulo-3-memoria-virtual-y-swap--virtual-memory--swap)
4. [Módulo 4: Permisos y Espacio de Usuario / Permissions & User Space](#módulo-4-permisos-y-espacio-de-usuario--permissions--user-space)
5. [Módulo 5: Servidores Gráficos, Wayland y Contenedores / Display Servers, Wayland & Containers](#módulo-5-servidores-gráficos-wayland-y-contenedores--display-servers-wayland--containers)
6. [Módulo 6: Audio (PipeWire) y Dispositivos (UDEV / Scrcpy) / Audio & Device Access](#módulo-6-audio-pipewire-y-dispositivos-udev--scrcpy--audio--device-access)
7. [Módulo 7: Aplicaciones Específicas y Sandboxes / Dedicated Apps & Sandboxes](#módulo-7-aplicaciones-específicas-y-sandboxes--dedicated-apps--sandboxes)
8. [Módulo 8: Redes en Virtualización y Contenedores / Virtualization & Container Networking](#módulo-8-redes-en-virtualización-y-contenedores--virtualization--container-networking)
9. [Módulo 9: Desinstalación y Purga Profunda de Software Multigestor / Multi-Package Software Removal & Deep Clean](#módulo-9-desinstalación-y-purga-profunda-de-software-multigestor--multi-package-software-removal--deep-clean)
10. [Módulo 10: Automatización Técnica, Documentación y Utilidades / Technical Automation, Documentation & Utilities](#módulo-10-automatización-técnica-documentación-y-utilidades--technical-automation-documentation--utilities)
11. [Módulo 11: Compiladores, Intérpretes y Transpiladores (Babel) / Compilers, Interpreters & Transpilers](#módulo-11-compiladores-intérpretes-y-transpiladores-babel--compilers-interpreters--transpilers)
12. [Módulo 12: Node.js, Bun y npm (Actualización y Permisos) / Node.js, Bun & npm (Updates & Permissions)](#módulo-12-nodejs-bun-y-npm-actualización-y-permisos--nodejs-bun--npm-updates--permissions)
13. [Glosario de Comandos Esenciales / Essential Commands Glossary](#glosario-de-comandos-esenciales--essential-commands-glossary)

---

## Módulo 1: Gestión de Paquetes (DPKG, APT y Pacstall) / Package Management

### 🇪🇸 Fundamento Teórico (Español)
En distribuciones basadas en Debian/Ubuntu:
- **DPKG (`dpkg`)** es la herramienta de bajo nivel encargada de desempaquetar, configurar y desinstalar paquetes binarios `.deb`.
- **APT (`apt`, `apt-get`)** es la capa superior que gestiona repositorios, resolución de dependencias complejas y descargas seguras vía HTTPS.
- **Pacstall** es un gestor de paquetes de terceros (estilo AUR de Arch Linux) diseñado para compilar paquetes desde código fuente o instalar versiones bleeding-edge en Ubuntu.

#### Problemas Comunes:
1. **Ficheros de Bloqueo Huérfanos (`lock` / `lock-frontend`):** Si un proceso de actualización (como `unattended-upgrades` o una terminal interrumpida con Ctrl+C) se cancela abruptamente, los archivos de bloqueo quedan en `/var/lib/dpkg/lock-frontend` y `/var/lib/apt/lists/lock`, impidiendo cualquier otra operación.
2. **Paquetes a medio configurar (`half-configured`) o rotos:** DPKG interrumpe la instalación si falla un script posterior a la instalación (`postinst`).
3. **Paquetes residuales (`rc`):** Paquetes cuyos binarios se eliminaron pero conservan archivos de configuración dispersos.
4. **Repositorios y PPAs rotos o duplicados:** Frecuentes errores `404 Not Found` en firmas GPG obsoletas que abortan `apt update`.

### 🇬🇧 Theory & Mechanics (English)
In Debian/Ubuntu architectures:
- **DPKG** operates at low level, unpacking `.deb` archives and running pre/post-installation maintainer scripts.
- **APT** coordinates dependency trees, network fetching, and repository mirrors.
- **Pacstall** serves as an AUR-like engine for Ubuntu, fetching recipes (`pacscript`) and compiling sources directly.

#### Scripts de este módulo:
* [`dpkg_apt/reparar_dpkg.sh`](dpkg_apt/reparar_dpkg.sh)
* [`dpkg_apt/apt_check.py`](dpkg_apt/apt_check.py)
* [`pacstall/reparar_pacstall.sh`](pacstall/reparar_pacstall.sh)

#### Procedimiento de Reparación Aplicado:
```bash
# 1. Configurar paquetes desatendidos
sudo dpkg --configure -a

# 2. Forzar resolución y descarga de dependencias rotas
sudo apt-get install -f -y

# 3. Purgar configuraciones residuales (estado 'rc')
dpkg -l | awk '/^rc/ {print $2}' | xargs -r sudo dpkg --purge

# 4. Saneamiento de caché
sudo apt-get clean && sudo apt-get autoremove -y

# 5. Diagnóstico de repositorios y servicios con Python:
python3 dpkg_apt/apt_check.py
```

---

## Módulo 2: Subsistema de Arranque, Núcleo y Servicios / Boot Subsystem, Kernel & Services

### 🇪🇸 Fundamento Teórico (Español)
El ciclo de arranque de Linux comienza con el firmware (UEFI/BIOS), que entrega el control a **GRUB2**. GRUB carga el **Kernel Linux** y la imagen de disco en memoria (**initramfs**), que a su vez ejecuta **systemd** (PID 1).

#### Problemas Comunes y Diagnósticos:
1. **Corrupción de `/boot/grub/grubenv`:** 
   El archivo `grubenv` es un bloque sin formato de exactamente 1024 bytes utilizado por GRUB para guardar variables de estado (por ejemplo, si el último arranque falló con `recordfail=1`). Si se corrompe por un apagón o escritura errónea, `systemctl` fallará con el servicio `grub-initrd-fallback.service`.
2. **Módulos de Kernel Incompatibles (`kvm_amd` en Intel):**
   Si una máquina tiene CPU Intel, el intento recurrente del sistema de cargar `kvm_amd` genera advertencias constantes en `journalctl`.
3. **Servicios de hardware inexistente:**
   Demonios como `bluetooth.service` consumen recursos e intentan activarse repetidamente mediante D-Bus si el equipo no posee tarjeta física Bluetooth.
4. **Volcados de error en `/var/crash`:**
   El demonio `apport` genera archivos `.crash` voluminosos cuando un programa falla. Si no se limpian periódicamente, llenan la partición raíz (`/`).
5. **Pila PAM incompleta en `xfce4-screensaver`:**
   Si `/etc/pam.d/xfce4-screensaver` carece de la regla `common-account`, el diálogo de desbloqueo falla y genera errores PAM en el Journal. Además, `apport-autoreport.service` puede quedar en estado `failed` tras acumular volcados en `/var/crash`.
6. **Corrupción o saturación de logs del sistema (`journald`/`syslog`):**
   Archivos rotados corruptos o desbordados bloquean la lectura de eventos críticos del sistema.

### 🇬🇧 Theory & Mechanics (English)
The boot sequence hands off from firmware to **GRUB2**, which stages kernel parameters and initiates **systemd**.

- **GRUB Environment Block (`grubenv`):** A rigid 1024-byte block storing boot counter flags. Corrupted sectors cause `grub-editenv` read errors and systemd service failures.
- **Kernel Modules & Modprobe:** Blacklisting unsupported virtualization drivers (e.g., preventing AMD KVM on Intel silicon) eliminates noise in kernel logs (`dmesg`).
- **PAM stacks for screen lockers:** Missing `common-account` includes in `/etc/pam.d/xfce4-screensaver` break unlock authentication. Resetting `apport-autoreport` and purging crash dumps clears stale failure states.
- **Deep Log Inspection & System Health:** Utilizing automated diagnostics (`detailed_check.py`, `inspect_logs.py`, `corregir_sistema_logs.sh`) isolates active core dumps and journal errors without service interruption.

#### Scripts de este módulo:
* [`sistema_y_mantenimiento/corregir_errores_root.sh`](sistema_y_mantenimiento/corregir_errores_root.sh)
* [`sistema_y_mantenimiento/corregir_errores_sistema.sh`](sistema_y_mantenimiento/corregir_errores_sistema.sh)
* [`sistema_y_mantenimiento/corregir_sistema_logs.sh`](sistema_y_mantenimiento/corregir_sistema_logs.sh)
* [`sistema_y_mantenimiento/corregir_sistema_root.sh`](sistema_y_mantenimiento/corregir_sistema_root.sh)
* [`sistema_y_mantenimiento/detailed_check.py`](sistema_y_mantenimiento/detailed_check.py)
* [`sistema_y_mantenimiento/fix_errors.sh`](sistema_y_mantenimiento/fix_errors.sh)
* [`sistema_y_mantenimiento/fix_system_errors.sh`](sistema_y_mantenimiento/fix_system_errors.sh)
* [`sistema_y_mantenimiento/fix_system_issues.sh`](sistema_y_mantenimiento/fix_system_issues.sh)
* [`sistema_y_mantenimiento/fix_system_logs_root.sh`](sistema_y_mantenimiento/fix_system_logs_root.sh)
* [`sistema_y_mantenimiento/inspect_logs.py`](sistema_y_mantenimiento/inspect_logs.py)
* [`sistema_y_mantenimiento/reparar_errores_sistema.sh`](sistema_y_mantenimiento/reparar_errores_sistema.sh)
* [`sistema_y_mantenimiento/reparar_sistema_y_logs.sh`](sistema_y_mantenimiento/reparar_sistema_y_logs.sh)
* [`sistema_y_mantenimiento/resolver_errores.sh`](sistema_y_mantenimiento/resolver_errores.sh)
* [`sistema_y_mantenimiento/solucionar_errores.sh`](sistema_y_mantenimiento/solucionar_errores.sh)
* [`sistema_y_mantenimiento/user_fixes.py`](sistema_y_mantenimiento/user_fixes.py)

#### Procedimiento de Reparación Aplicado:
```bash
# Recrear el bloque de entorno de GRUB limpio:
sudo rm -f /boot/grub/grubenv
sudo grub-editenv /boot/grub/grubenv create
sudo grub-editenv /boot/grub/grubenv set recordfail=0
sudo update-grub

# Enmascarar servicio sin soporte de hardware:
sudo systemctl mask bluetooth.service

# Bloquear carga de kvm_amd:
echo "install kvm_amd /bin/true" | sudo tee /etc/modprobe.d/disable-kvm-amd.conf

# Purgar informes de caídas huérfanos:
sudo rm -rf /var/crash/*

# Reparar la pila PAM del salvapantallas de XFCE:
sudo grep -q common-account /etc/pam.d/xfce4-screensaver || \
  printf '@include common-auth\n@include common-account\n@include common-password\n@include common-session\n' | sudo tee /etc/pam.d/xfce4-screensaver

# Resetear el estado de apport y sanear el chroot de Postfix:
sudo systemctl reset-failed apport-autoreport.service
sudo chown root:root /var/spool/postfix/etc/resolv.conf
sudo chmod 644 /var/spool/postfix/etc/resolv.conf

# Ejecutar chequeo detallado y corrección de logs:
sudo bash sistema_y_mantenimiento/corregir_sistema_logs.sh
python3 sistema_y_mantenimiento/detailed_check.py

# Correcciones root tras auditoría de logs (AnyDesk, udev Android, Flatpak, GRUB):
sudo bash sistema_y_mantenimiento/corregir_errores_root.sh

# Correcciones específicas: VirtualBox VNC, Postfix, spice-vdagent, journald y logrotate:
sudo bash sistema_y_mantenimiento/fix_system_logs_root.sh
```

---

## Módulo 3: Memoria Virtual y Swap / Virtual Memory & Swap

### 🇪🇸 Fundamento Teórico (Español)
La **Memoria Swap** es un espacio en disco (partición o fichero) que el kernel Linux utiliza como extensión de la memoria RAM mediante paginación. Cuando la memoria física escasea, las páginas inactivas se transfieren a la Swap para evitar que el mecanismo **OOM Killer** (Out-Of-Memory Killer) termine procesos críticos.

#### Parámetros Clave del Kernel:
- **`vm.swappiness` (0 a 100):** Determina la agresividad con la que el kernel intercambia memoria anónima por swap frente a desalojar páginas de caché del sistema de archivos (`page cache`). Un valor de 10 a 60 es recomendado para escritorios y estaciones de trabajo modernas.
- **Seguridad (`chmod 600`):** Dado que la Swap contiene volcados crudos de la RAM (que pueden incluir contraseñas y claves privadas), **solo root** debe tener permisos de lectura y escritura.

### 🇬🇧 Theory & Mechanics (English)
Virtual memory pages out inactive segments to non-volatile storage to protect system responsiveness and prevent system crashes caused by OOM events.

#### Script de este módulo:
* [`memoria_swap/setup_swap.sh`](memoria_swap/setup_swap.sh)

#### Procedimiento Técnico de Creación:
```bash
# 1. Asignar espacio contiguo en disco (ej. 4GB o según RAM)
sudo fallocate -l 4G /swapfile || sudo dd if=/dev/zero of=/swapfile bs=1M count=4096 status=progress

# 2. Asegurar permisos restrictivos contra lecturas no autorizadas
sudo chmod 600 /swapfile

# 3. Formatear como estructura Swap e iniciarla
sudo mkswap /swapfile
sudo swapon /swapfile

# 4. Hacerlo persistente en fstab
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
```

---

## Módulo 4: Permisos y Espacio de Usuario / Permissions & User Space

### 🇪🇸 Fundamento Teórico (Español)
En el modelo de seguridad POSIX de Linux:
- Cada archivo y carpeta pertenece a un `Usuario` (UID) y a un `Grupo` (GID).
- Un error muy común ocurre cuando el usuario ejecuta comandos gráficos o herramientas de desarrollo precedidas de `sudo` (ej: `sudo pip install`, `sudo app`). Esto crea carpetas dentro de `/home/$USER/` con propietario `root:root`.
- Como consecuencia, el usuario normal pierde acceso a su propia base de datos de configuraciones (`~/.cache/dconf`), perdiendo ajustes visuales, asociaciones de archivos en `mimeapps.list` o provocando cierres inesperados en aplicaciones de escritorio.

### 🇬🇧 Theory & Mechanics (English)
Running utilities inside `$HOME` using `sudo` pollutes the home directory hierarchy with `root:root` ownership, breaking desktop session IPC, dconf databases, and MIME type caches.

#### Scripts de este módulo:
* [`permisos/reparar_permisos.sh`](permisos/reparar_permisos.sh)
* [`sistema_y_mantenimiento/user_fixes.py`](sistema_y_mantenimiento/user_fixes.py)

#### Procedimiento Técnico de Corrección:
```bash
# Restaurar la propiedad legítima al usuario:
sudo chown -R bender:bender /home/bender/.config /home/bender/.cache /home/bender/.local

# Asegurar permisos estrictos en la base de datos de dconf (evita lectura por terceros):
chmod 700 /home/bender/.cache/dconf

# Saneamiento de volcados y temporales huérfanos del usuario:
python3 sistema_y_mantenimiento/user_fixes.py
```

---

## Módulo 5: Servidores Gráficos, Wayland y Contenedores / Display Servers, Wayland & Containers

### 🇪🇸 Fundamento Teórico (Español)
Linux está en transición de **X11** (X.Org) a **Wayland**:
- **Wayland** es un protocolo moderno donde cada ventana está aislada y el compositor se encarga directamente del renderizado sin servidor intermedio.
- **Waydroid** es un entorno de contenedorización basado en LXC que ejecuta un sistema Android completo sobre el kernel Linux del anfitrión mediante `binder` y `ashmem`. Waydroid requiere de forma estricta un compositor Wayland para renderizar su interfaz.
- **Problema de compatibilidad:** Si el usuario tiene una sesión gráfica X11 (como XFCE tradicional), Waydroid falla. Para solucionarlo, se puede usar **`cage`**, un compositor Wayland kiosco que se ejecuta anidado dentro de una ventana de X11.
- **Portales XDG y OBS:** En Wayland, una aplicación no puede espiar la pantalla de otra. Para capturar video en OBS Studio, se requiere `xdg-desktop-portal-wlr` junto con PipeWire para compartir el flujo de video con consentimiento explícito del compositor.

### 🇬🇧 Theory & Mechanics (English)
Wayland isolates graphical surfaces. Applications like Waydroid depend natively on Wayland buffers. When running under an X11 desktop, a nested compositor such as `cage` provides an in-window Wayland canvas. Capturing video (via OBS Studio) relies on standard `xdg-desktop-portal` IPC bridges over PipeWire.

#### Scripts de este módulo:
* [`waydroid_y_wayland/iniciar_waydroid.sh`](waydroid_y_wayland/iniciar_waydroid.sh)
* [`waydroid_y_wayland/reparar_wayland_waydroid_obs.sh`](waydroid_y_wayland/reparar_wayland_waydroid_obs.sh)
* [`variety_fondo_pantalla/set_wallpaper_parcheado.sh`](variety_fondo_pantalla/set_wallpaper_parcheado.sh)

---

## Módulo 6: Audio (PipeWire) y Dispositivos (UDEV / Scrcpy) / Audio & Device Access

### 🇪🇸 Fundamento Teórico (Español)
- **PipeWire y WirePlumber:** PipeWire unifica el procesamiento de audio y vídeo de baja latencia en Linux. **WirePlumber** es su gestor de políticas y sesiones. La falta de módulos SPA (como `libspa-0.2-libcamera`) genera fallos y mensajes de advertencia continuos al negociar nodos multimedia.
- **Reglas UDEV:** El subsistema de UDEV asigna dinámicamente nodos en `/dev/` cuando se conecta hardware por USB. Para que aplicaciones como **Scrcpy** o **ADB** puedan comunicarse con teléfonos Android sin necesidad de usar `sudo`, el paquete `android-udev-rules` añade reglas que otorgan permisos al grupo local `plugdev` o `adbusers`.

### 🇬🇧 Theory & Mechanics (English)
- **PipeWire Architecture:** Dynamic low-latency media graph coordinated by WirePlumber. Missing SPA (Simple Plugin API) packages trigger negotiation stalls.
- **UDEV Rules:** Dynamic device node permission granting for USB peripherals. Installing `android-udev-rules` avoids root requirement when communicating via ADB/Scrcpy.

#### Script de este módulo:
* [`pipewire_scrcpy/reparar_pipewire_scrcpy.sh`](pipewire_scrcpy/reparar_pipewire_scrcpy.sh)

#### Procedimiento Técnico:
```bash
# Instalar plugins SPA requeridos:
sudo apt-get install -y libspa-0.2-libcamera android-udev-rules

# Recargar reglas udev en caliente:
sudo udevadm control --reload-rules && sudo udevadm trigger

# Reiniciar sesión de WirePlumber en el espacio de usuario:
systemctl --user restart wireplumber.service
```

---

## Módulo 7: Aplicaciones Específicas y Sandboxes / Dedicated Apps & Sandboxes

### 🇪🇸 Fundamento Teórico (Español)
1. **Engrampa (`reparar_engrampa_root.sh`):**
   Engrampa es el archivador de escritorio de MATE/XFCE. La versión estándar sufría fallos críticos de segmentación (`SIGSEGV`) y vulnerabilidades de seguridad (CVE-2023-52138) al procesar archivos RAR generados con la versión 7.x. Este script parchea el código fuente y recompila el paquete en Debian/Ubuntu para habilitar soporte total de contraseñas y estabilidad.
2. **RetroArch en Flatpak (`reparar_retroarch.sh`):**
   Las aplicaciones Flatpak se ejecutan en un contenedor aislado con su propio `$HOME` virtual en `~/.var/app/org.libretro.RetroArch/`. Si los directorios de shaders, logs o configuración no coinciden con los permisos del contenedor, RetroArch puede perder perfiles de mandos o fallar silenciosamente al iniciar cores.
3. **OpenCode AI (`instalar_opencode_root.sh`):**
   Integra de forma global binarios basados en entornos Node/NVM creando enlaces simbólicos protegidos en `/usr/local/bin` con resolución de rutas del usuario original mediante `$SUDO_USER`.
4. **Steam (`reparar_steam_root.sh` & `reparar_steam_dispositivos_graficos_proton_root.sh`):**
   - **Dependencias de paquetes y steamdeps:** El cliente invoca `steamdeps` mediante la cabecera `#!/usr/bin/env python3`. Si Homebrew/Linuxbrew está instalado, resuelve al Python de Homebrew provocando el error `Couldn't import apt`. Se soluciona forzando `/usr/bin/python3` y reinstalando librerías.
   - **Dispositivos, Gráficos y Proton:** Configura reglas udev de mandos (`steam-devices`), backend VDPAU/VA-API (`libvdpau-va-gl1`), desactiva variables globales conflictivas (`LIBVA_DRIVER_NAME`), y aumenta los límites de descriptores de archivos `nofile` para evitar cuelgues con Esync/Proton.

### 🇬🇧 Theory & Mechanics (English)
1. **Engrampa Patching:** Resolves memory corruption and CVE-2023-52138 path-traversal vulnerabilities with upstream patches compiled locally.
2. **Flatpak Sandboxing:** Isolates runtime configs under `~/.var/app/` requiring synchronized user namespaces.
3. **OpenCode AI Global Binding:** Hooks user-level node installations into `/usr/local/bin` preserving legitimate environment paths.
4. **Steam Dependency Resolution:** Steam's `steamdeps` helper uses `#!/usr/bin/env python3`, which can resolve to a Homebrew interpreter without Debian's `apt` bindings. Pinning the shebang to the system Python restores the `python3-apt` module used by Steam's package checks.

#### Scripts de este módulo:
* [`engrampa/reparar_engrampa_root.sh`](engrampa/reparar_engrampa_root.sh)
* [`retroarch/reparar_retroarch.sh`](retroarch/reparar_retroarch.sh)
* [`opencode/instalar_opencode_root.sh`](opencode/instalar_opencode_root.sh)
* [`steam/reparar_steam_root.sh`](steam/reparar_steam_root.sh)
* [`steam/reparar_steam_dispositivos_graficos_proton_root.sh`](steam/reparar_steam_dispositivos_graficos_proton_root.sh)

---

## Módulo 8: Redes en Virtualización y Contenedores / Virtualization & Container Networking

### 🇪🇸 Fundamento Teórico (Español)
Los hipervisores como **VMware Workstation**, **VirtualBox** y **KVM/QEMU** crean adaptadores de red virtuales (puentes y NAT como `vmnet1`, `vmnet8`, `virbr0`, `vboxnet0`).
- **Conflictos Frecuentes:**
  1. Demonios de red como `NetworkManager` o `systemd-networkd` intentan gestionar indebidamente las interfaces virtuales de VMware o libvirt, provocando caídas de DHCP en los sistemas invitados.
  2. Servicios no iniciados (`vmware-networks.service` o `libvirtd.service`) tras actualizaciones del kernel impiden que las máquinas virtuales obtengan conectividad con el exterior.
  3. Colisión de tablas de enrutamiento y reglas `iptables` / `nftables` entre Docker, Waydroid y los bridges de virtualización.

### 🇬🇧 Theory & Mechanics (English)
Hypervisors configure bridge and NAT tap devices for guest I/O. Host NetworkManager rules must ignore hypervisor virtual interfaces (`unmanaged-devices`), while kernel filtering rules (`sysctl net.ipv4.ip_forward=1`) must be explicitly enforced.

#### Script de este módulo:
* [`red_y_vms/reparar_red_vms.sh`](red_y_vms/reparar_red_vms.sh)

#### Procedimiento Técnico:
```bash
# Habilitar reenvío de paquetes IP para puentes y NAT:
sudo sysctl -w net.ipv4.ip_forward=1

# Reiniciar servicios de red virtual en VMware:
sudo vmware-networks --stop && sudo vmware-networks --start

# Diagnóstico y reparación integral de red para VMs:
sudo bash red_y_vms/reparar_red_vms.sh
```

---

## Módulo 9: Desinstalación y Purga Profunda de Software Multigestor / Multi-Package Software Removal & Deep Clean

### 🇪🇸 Fundamento Teórico (Español)
En estaciones de trabajo modernas, las aplicaciones pueden instalarse a través de múltiples canales simultáneos: **APT**, **Flatpak**, **Snap**, **Pacstall**, **Homebrew**, **Pipx** y **NPM**.
- **Problema de Desinstalación Incompleta:** Desinstalar un paquete por un solo gestor a menudo deja accesos directos `.desktop` en `~/.local/share/applications/`, servicios de inicio automático en `~/.config/autostart/` y gigabytes de datos residuales en `/var/` o `~/.cache/`.
- **Software no deseado o parental:** Requiere una auditoría multidominio que busque cadenas clave en todos los gestores y limpie rastros de configuración sin alterar dependencias legítimas del sistema.

### 🇬🇧 Theory & Mechanics (English)
Modern Linux setups contain multi-layered packaging ecosystems. Full deinstallation requires orchestrating queries across `dpkg`, `flatpak list`, `snap list`, and user space XDG directory caches.

#### Script de este módulo:
* [`desinstalacion_software/eliminar_software_menores.sh`](desinstalacion_software/eliminar_software_menores.sh)

#### Procedimiento Técnico:
```bash
# Ejecutar auditoría y purga profunda multigestor:
sudo bash desinstalacion_software/eliminar_software_menores.sh
```

---

## Módulo 10: Automatización Técnica, Documentación y Utilidades / Technical Automation, Documentation & Utilities

### 🇪🇸 Fundamento Teórico (Español)
1. **Generación Automatizada de Hojas de Cálculo (`reportes_excel/`):**
   Scripts basados en `openpyxl` y `pandas` que generan informes estructurados (control operativo, SAT de incidencias de TI, balances 2025) aplicando tipografía corporativa, estilos condicionales y fórmulas calculadas de manera determinista.
2. **Documentación Técnica y Visión Artificial (`guias_y_manuales/`):**
   - **Xbox Retail & Dev Mode (`xbox_retroarch/`):** Generación de manuales ODT y DOCX con empaquetado de imágenes explicativas sobre estructuras de BIOS, resolución de errores comunes y configuraciones óptimas de núcleos.
   - **Netbook Samsung N150 (`samsung_n150/`):** Suite de 36 scripts de computer vision (PIL/NumPy) que procesan fotografías de alta resolución del equipo, localizan bordes, puertos (USB, VGA, Ethernet, Audio, Card Reader) e insertan señalizaciones automáticas para ensamblar la infografía técnica de referencia.
   - **Dispositivos TCL (`tcl/`):** Maquetación de guías técnicas en HTML/ODT.
3. **Entornos Windows y Compatibilidad (`activacion_windows/`):**
   Contiene `MAS_AIO.cmd` (Microsoft Activation Scripts) para tareas de soporte técnico multiplataforma en entornos con arranque dual o máquinas virtuales Windows.

### 🇬🇧 Theory & Mechanics (English)
Programmatic generation of documentation and assets using Python libraries (`Pillow`, `openpyxl`, `python-docx`), streamlining technical reporting and hardware schematic creation.

#### Scripts de este módulo:
* [`reportes_excel/`](reportes_excel/) (`generate_all_co_sheets.py`, `generate_excel_report.py`, etc.)
* [`guias_y_manuales/xbox_retroarch/`](guias_y_manuales/xbox_retroarch/) (`build_manual_odt.py`, etc.)
* [`guias_y_manuales/samsung_n150/`](guias_y_manuales/samsung_n150/) (`make_samsung_n150_guide.py`, etc.)
* [`guias_y_manuales/tcl/generar_manual_tcl.py`](guias_y_manuales/tcl/generar_manual_tcl.py)
* [`activacion_windows/MAS_AIO.cmd`](activacion_windows/MAS_AIO.cmd)

---

## Módulo 11: Compiladores, Intérpretes y Transpiladores (Babel) / Compilers, Interpreters & Transpilers

### 🇪🇸 Fundamento Teórico (Español)
1. **Compiladores nativos y compilación cruzada:** GCC, G++ y Clang generan binarios nativos en Linux. MinGW-w64 y el target Rust `x86_64-pc-windows-gnu` permiten producir `.exe`/`.dll` de Windows desde Ubuntu/Debian.
2. **Intérpretes y entornos de ejecución:** Python, Node.js, Java (JVM), PHP, Ruby, Perl y Lua ejecutan código a través de un runtime; Go y .NET compilan a binarios o bytecode autónomo.
3. **Babel (`@babel/core`, `@babel/cli`, `@babel/preset-env`):** es el transpilador JavaScript de referencia. Convierte sintaxis ES2015+ y JSX a código compatible con navegadores o versiones antiguas de Node. Complementa a TypeScript (`tsc`) y a `esbuild`: estos compilan o empaquetan, mientras Babel aplica transformaciones dirigidas por presets.
4. **Instaladores por plataforma:** `instalar_compiladores_linux.sh` usa `apt`, `npm` y `rustup` con privilegios `root`; `instalar_compiladores_windows.ps1` usa `winget` y `npm` desde PowerShell con privilegios de Administrador.

### 🇬🇧 Theory & Mechanics (English)
1. **Native and cross compilation:** GCC/G++/Clang produce Linux binaries; MinGW-w64 and the Rust `x86_64-pc-windows-gnu` target emit Windows executables from Debian/Ubuntu hosts.
2. **Runtimes:** Python, Node.js, the JVM, PHP, Ruby, Perl and Lua interpret source or bytecode, whereas Go and .NET build standalone artifacts.
3. **Babel:** the standard JavaScript transpiler. Presets such as `@babel/preset-env` rewrite modern syntax and JSX for older browsers or Node versions, complementing TypeScript and `esbuild`.
4. **Platform installers:** the Linux script relies on `apt`/`rustup` with `sudo`; the Windows script relies on `winget`/`npm` in an elevated PowerShell session.

#### Scripts de este módulo:
* [`instalacion_compiladores/instalar_compiladores_linux.sh`](instalacion_compiladores/instalar_compiladores_linux.sh)
* [`instalacion_compiladores/instalar_compiladores_windows.ps1`](instalacion_compiladores/instalar_compiladores_windows.ps1)

---

## Módulo 12: Node.js, Bun y npm (Actualización y Permisos) / Node.js, Bun & npm (Updates & Permissions)

### 🇪🇸 Fundamento Teórico (Español)
1. **Instalaciones paralelas:** Node.js y npm pueden proceder de APT (`/usr/bin`), de nvm (`~/.config/nvm`), de Linuxbrew o de instaladores oficiales. Mezclar binarios y prefijos distintos provoca versiones incoherentes, `EACCES` y módulos globales invisibles.
2. **Prefijo global:** npm instala paquetes globales en el prefijo configurado. En Ubuntu/Debian el prefijo de APT es `/usr/local`, por lo que actualizar con `/usr/bin/npm --prefix /usr/local` evita tocar la instalación de nvm o Linuxbrew.
3. **Cachés de usuario:** npm, Bun y nvm guardan datos en `~/.npm`, `~/.bun` y `~/.config/nvm`. Si se ejecutaron comandos con `sudo`, estos directorios pueden quedar propiedades de `root`; el usuario pierde la capacidad de escribir y las instalaciones fallan con `EACCES`.
4. **Reparación determinista:** el script eleva privilegios solo cuando es necesario, actualiza primero la paquetería del sistema, después los globales de `/usr/local` y finalmente devuelve la propiedad de las cachés al usuario original (`SUDO_USER`).

### 🇬🇧 Theory & Mechanics (English)
1. **Parallel installations:** Node.js/npm may come from APT (`/usr/bin`), nvm (`~/.config/nvm`), Linuxbrew or vendor installers. Mixing prefixes causes version drift, `EACCES` errors and invisible global modules.
2. **Global prefix:** on Ubuntu/Debian APT uses `/usr/local` as the global prefix. Calling `/usr/bin/npm --prefix /usr/local` updates the system copy without touching nvm or Linuxbrew.
3. **User caches:** npm, Bun and nvm store data in `~/.npm`, `~/.bun` and `~/.config/nvm`. Running commands through `sudo` can leave those directories owned by `root`, breaking subsequent user installs.
4. **Deterministic repair:** the script upgrades system packages, then `/usr/local` globals, and finally restores cache ownership to the original user (`SUDO_USER`).

#### Script de este módulo:
* [`nodejs_bun_npm/correcciones_root_bun_npm.sh`](nodejs_bun_npm/correcciones_root_bun_npm.sh)

#### Procedimiento Técnico / Technical Procedure:
```bash
# Ejecutar con sudo; el script se re-ejecuta con sudo si hace falta:
sudo bash nodejs_bun_npm/correcciones_root_bun_npm.sh

# Equivalente manual de la actualización del prefijo de APT:
sudo /usr/bin/npm update -g --prefix /usr/local

# Devolver la propiedad de las cachés al usuario real:
sudo chown -R "$USER:$USER" ~/.npm ~/.bun ~/.config/nvm
```

---

## Glosario de Comandos Esenciales / Essential Commands Glossary

| Comando / Command | Función Principal / Main Purpose | Nivel de Riesgo / Risk |
| :--- | :--- | :---: |
| `systemctl status <unidad>` | Inspecciona el estado de un servicio del sistema. | Inocuo (Lectura) |
| `journalctl -xeu <unidad>` | Muestra logs detallados de error de un servicio específico. | Inocuo (Lectura) |
| `dpkg --configure -a` | Configura paquetes pendientes desempaquetados. | Seguro / Reparación |
| `apt-get install -f` | Repara el árbol de dependencias rotas del sistema. | Seguro / Reparación |
| `udevadm control --reload` | Recarga reglas de hardware USB/dispositivos sin reiniciar. | Seguro |
| `grub-editenv create` | Crea un bloque de entorno vacío para GRUB2. | Moderado (Requiere root) |
| `fallocate -l <tamaño> <ruta>` | Reserva espacio continuo en disco para archivos Swap. | Moderado (Espacio) |
| `chown -R <user>:<group> <ruta>` | Reasigna la propiedad de archivos y subdirectorios. | Moderado |
| `vmware-networks --start` | Inicia demonios y adaptadores virtuales de red en VMware. | Seguro |
| `sysctl -w net.ipv4.ip_forward=1`| Habilita reenvío IP para interfaces virtuales y bridges. | Moderado |
| `flatpak list` / `snap list` | Audita paquetes instalados en contenedores Flatpak/Snap. | Inocuo (Lectura) |
| `python3 <script>.py` | Ejecuta utilidades de diagnóstico, generación u hojas de cálculo. | Inocuo / Seguro |

## Apéndice: Windows

1. Instala WSL2 con `wsl --install` y trabaja desde la distro Ubuntu.
2. Para sincronizar espejos desde PowerShell, define `GITLAB_TOKEN` o `GH_TOKEN` y ejecuta el `.ps1` correspondiente en `scripts/`.
3. Comprueba el resultado con `git status` y con `git ls-remote` en ambas plataformas.


## Apéndice: Android

1. Instala Termux desde F-Droid (no desde Google Play) y ejecuta `pkg update && pkg install git openssh`.
2. Clona el repositorio y entra en él: `git clone <url> && cd <repo>`.
3. Para sincronizar espejos desde el móvil, define `GITLAB_TOKEN` o `GH_TOKEN` y ejecuta `scripts/mirror-to-gitlab.termux.sh` o `scripts/mirror-to-github.termux.sh`.
4. Verifica con `git status`, `git ls-remote` y comprobando que los cambios aparecen en la otra plataforma.


## Apéndice: versión Windows (.NET)

1. Instala el SDK de .NET 10 y abre PowerShell en `dotnet/MirrorNet`.
2. Compila con `dotnet publish -c Release -r win-x64 --self-contained false`.
3. Define `GITLAB_TOKEN` o `GH_TOKEN` y ejecuta `MirrorNet.exe --to=gitlab` o `--to=github`.
4. El programa comprueba cada código de salida de `git` y avisa si falla algo.
