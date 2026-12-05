# Guía didáctica: Scripts de Reparación y Mantenimiento del Sistema / System Repair & Maintenance Scripts

[Español](README.md) · [English](README_EN.md) · [Bable/Asturianu](README_AST.md) · [Guía ES](GUIA_DIDACTICA.md) · [Guía EN](GUIA_DIDACTICA_EN.md) · [Guía AST](GUIA_DIDACTICA_AST.md)

## Oxetivu

Aprender a usar `activacion_windows/MAS_AIO.cmd` pasu a pasu, entender cada opción y comprobar el resultáu.

## Antes d’empezar

Ubicación / Path: /home/bender/Descargas/scripts_reparacion/

## Pasu 1. Preparar l’entornu

```bash
git clone https://github.com/BENDER35/scripts_utiles_linux.git
cd scripts_utiles_linux
chmod +x activacion_windows/MAS_AIO.cmd
```

## Pasu 2. Probar de forma segura

Executa primero l’ayuda o’l modo simulación (si esiste) y llee la salida:

```bash
./activacion_windows/MAS_AIO.cmd --help
```

## Pasu 3. Executar un casu real

| Categoría | Script | Privilexu / Entornu | Descripción Curtia |
| :--- | :--- | :---: | :--- |
| **activacion_windows** | `MAS_AIO.cmd` | Alministrador (Windows) | Script All-in-One d’activación para Windows y Office (Microsoft Activation Scripts). |
| **desinstalacion_software** | `eliminar_software_menores.sh` | Root (`sudo`) | Detección y purga fonda de software infantil/educativu n’apt, flatpak, snap, pacstall, brew y npm. |
| **dpkg_apt** | `apt_check.py` | Usuariu / Root | Diagnósticu rápidu de dependencies, repositorios PPA y conflictos nos servicios APT. |
| **dpkg_apt** | `reparar_dpkg.sh` | Root (`sudo`) | Desanicia bloqueos, repara dependencies y purga paquetes en estáu residual (`rc`). |
| **nodejs_bun_npm** | `correcciones_root_bun_npm.sh` | Root (`sudo`) | Actualiza Node.js/npm d’APT y los globales de `/usr/local`, y correxi la propiedá de les cachés de npm, Bun y nvm. |
| **sistema_y_mantenimiento** | `corregir_errores_root.sh` | Root (`sudo`) | Corrixi el `PIDFile` d’AnyDesk, regles udev duplicaes, `/var/crash`, Flatpak, dpkg/APT, initramfs y GRUB. |
| **sistema_y_mantenimiento** | `fix_system_logs_root.sh` | Root (`sudo`) | Repara VirtualBox VNC ExtPack, apport, Postfix, spice-vdagent, journald, logrotate y permisos d’APT. |

### Novedaes de la v2026.12.05

- `nodejs_bun_npm/correcciones_root_bun_npm.sh` — actualiza Node.js/npm d’APT, los paquetes globales de `/usr/local` y devuelve la propiedá de `~/.npm`, `~/.bun` y `~/.config/nvm`.
- `sistema_y_mantenimiento/corregir_errores_root.sh` — consolida regles udev d’Android, corrixi AnyDesk, llimpia volcados, repara Flatpak/dpkg/APT y regenera initramfs/GRUB.
- `sistema_y_mantenimiento/fix_system_logs_root.sh` — aplica correcciones d’auditoría de logs (VirtualBox VNC, Postfix, spice-vdagent, journald, logrotate) y valida boot.log y GRUB.
- Correición del espeyu: eliminóse una llave sobrante en `scripts/mirror-to-github.sh` y na so variante Termux, y validóse la sincronización GitLab → GitHub.

## Pasu 4. Comprobar

- Mira los ficheros xeneraos y la salida de terminal.
- Usa `git status` pa confirmar que nun hai cambeos inesperaos.
- Si da fallu, vuelve executar con `--help` y revisa los requisitos.

## Exercicios

1. Executa el script con cada opción principal y anota les diferencies.
2. Cambia un parámetru y esplica cómo cambia’l resultáu.
3. Restaura l’estáu inicial con `git checkout -- .`.

## Problemes habituales

| Síntoma | Aición |
|---|---|
| `Permission denied` | `chmod +x activacion_windows/MAS_AIO.cmd` |
| Falta un módulu de Python | `python3 -m pip install <módulu>` |
| L’espeyu nun sincroniza | Comprueba los secretos `GITLAB_TOKEN` / `GH_TOKEN` |

## Glosariu

- **script**: ficheru con instrucciones pa automatizar una xera.
- **espeyu**: copia idéntica del repositoriu n’otra plataforma.
- **dry-run**: simulación que nun cambia nada.

Pa más contestu: Ubicación / Path: /home/bender/Descargas/scripts_reparacion/.

## Apéndiz: Windows

1. Instala WSL2 con `wsl --install` y trabaya dende la distro Ubuntu.
2. Pa sincronizar espeyos dende PowerShell, define `GITLAB_TOKEN` o `GH_TOKEN` y executa’l `.ps1` correspondiente en `scripts/`.
3. Comprueba’l resultáu con `git status` y `git ls-remote` en dambes plataformes.


## Apéndiz: Android

1. Instala Termux dende F-Droid (non de Google Play) y executa `pkg update && pkg install git openssh`.
2. Clona’l repositoriu: `git clone <url> && cd <repo>`.
3. Pa sincronizar espeyos dende’l móvil, define `GITLAB_TOKEN` o `GH_TOKEN` y executa `scripts/mirror-to-gitlab.termux.sh` o `scripts/mirror-to-github.termux.sh`.
4. Comprueba con `git status`, `git ls-remote` y viendo los cambios na otra plataforma.


## Apéndiz: versión de Windows (.NET)

1. Instala’l SDK de .NET 10 y abre PowerShell en `dotnet/MirrorNet`.
2. Compila con `dotnet publish -c Release -r win-x64 --self-contained false`.
3. Define `GITLAB_TOKEN` o `GH_TOKEN` y executa `MirrorNet.exe --to=gitlab` o `--to=github`.
4. El programa comprueba cada códigu de salida de `git` y avisa si da fallu daqué.
