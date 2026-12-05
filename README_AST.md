# Scripts de Reparación y Mantenimiento del Sistema / System Repair & Maintenance Scripts

[Español](README.md) · [English](README_EN.md) · [Bable/Asturianu](README_AST.md) · [Guía ES](GUIA_DIDACTICA.md) · [Guía EN](GUIA_DIDACTICA_EN.md) · [Guía AST](GUIA_DIDACTICA_AST.md)

> Documentación en castellán, inglés y bable/asturianu.

## Descripción

Ubicación / Path: /home/bender/Descargas/scripts_reparacion/

Cabera actualización (v2026.12.05): nueva categoría `nodejs_bun_npm/` y dos scripts de corrección de sistema/logs en `sistema_y_mantenimiento/`. Tamién se correxió y verificó l’espeyu GitLab → GitHub.

## Ficheros principales

- `activacion_windows/MAS_AIO.cmd`
- `desinstalacion_software/eliminar_software_menores.sh`
- `dpkg_apt/apt_check.py`
- `dpkg_apt/reparar_dpkg.sh`
- `engrampa/reparar_engrampa_root.sh`
- `guias_y_manuales/samsung_n150/analyze_front.py`
- `guias_y_manuales/samsung_n150/analyze_front_details.py`
- `guias_y_manuales/samsung_n150/compare_views.py`
- `guias_y_manuales/samsung_n150/download_check.py`
- `guias_y_manuales/samsung_n150/download_more.py`
- `guias_y_manuales/samsung_n150/find_left_ports.py`
- `guias_y_manuales/samsung_n150/find_manual_pdf.py`
- `nodejs_bun_npm/correcciones_root_bun_npm.sh`
- `sistema_y_mantenimiento/corregir_errores_root.sh`
- `sistema_y_mantenimiento/fix_system_logs_root.sh`


## Requisitos

- Git y un terminal con Bash (Linux, macOS o WSL).
- Python 3 o PowerShell, según el script.
- Permisos d’execución: `chmod +x *.sh`.

## Instalación

```bash
git clone https://github.com/BENDER35/scripts_utiles_linux.git
cd scripts_utiles_linux
chmod +x *.sh scripts/*.sh 2>/dev/null || true
```

## Usu

| Categoría | Script | Privilexu / Entornu | Descripción Curtia |
| :--- | :--- | :---: | :--- |
| **activacion_windows** | `MAS_AIO.cmd` | Alministrador (Windows) | Script All-in-One d’activación para Windows y Office (Microsoft Activation Scripts). |
| **desinstalacion_software** | `eliminar_software_menores.sh` | Root (`sudo`) | Detección y purga fonda de software infantil/educativu n’apt, flatpak, snap, pacstall, brew y npm. |
| **dpkg_apt** | `apt_check.py` | Usuariu / Root | Diagnósticu rápidu de dependencies, repositorios PPA y conflictos nos servicios APT. |
| **dpkg_apt** | `reparar_dpkg.sh` | Root (`sudo`) | Desanicia bloqueos, repara dependencies y purga paquetes en estáu residual (`rc`). |
| **nodejs_bun_npm** | `correcciones_root_bun_npm.sh` | Root (`sudo`) | Actualiza Node.js/npm d’APT y los paquetes globales de `/usr/local`, y correxi la propiedá de les cachés de npm, Bun y nvm. |
| **sistema_y_mantenimiento** | `corregir_errores_root.sh` | Root (`sudo`) | Corrixi el `PIDFile` d’AnyDesk, les regles udev d’Android duplicaes, `/var/crash`, Flatpak, dpkg/APT, initramfs y GRUB. |
| **sistema_y_mantenimiento** | `fix_system_logs_root.sh` | Root (`sudo`) | Repara VirtualBox VNC ExtPack, apport, Postfix, spice-vdagent, journald, logrotate y permisos d’APT; valida boot.log y grub.cfg. |

Usa siempres `--help` pa ver les opciones reales.

## Espeyu automáticu

Sincronización bidireccional GitHub ↔ GitLab con GitHub Actions y GitLab CI. Los tokens guárden(se) como secretos (`GITLAB_TOKEN` en GitHub, `GH_TOKEN` en GitLab).

- GitHub: `BENDER35/scripts_utiles_linux`
- GitLab: `BENDER_5000/scripts_utiles_linux`

Pa forzar una sincronización manual, executa `scripts/mirror-to-gitlab.sh` o `scripts/mirror-to-github.sh`. Comprueba dambes partes con:

```bash
git ls-remote https://github.com/BENDER35/scripts_utiles_linux.git refs/heads/main
git ls-remote https://gitlab.com/BENDER_5000/scripts_utiles_linux.git refs/heads/main
```

## Llicencia

Mira el ficheru `LICENSE` del repositoriu.

## Usu en Windows

- **WSL2 (recomendáu):** executar `wsl --install`, abrir Ubuntu y executar los scripts `.sh` como en Linux.
- **PowerShell nativu:** los scripts d’espeyu tienen versión `.ps1` en `scripts/`:

```powershell
$env:GITLAB_TOKEN = "el-to-token-de-gitlab"
.\scripts\mirror-to-gitlab.ps1
$env:GH_TOKEN = "el-to-token-de-github"
.\scripts\mirror-to-github.ps1
```

- Si’l script principal ye solo Bash, executalu dende WSL o Git Bash.


## Usu n'Android

- **Termux (recomendáu):** instala Termux dende F-Droid y executa `pkg update && pkg install git openssh`; dempués clona’l repositoriu con `git clone <url>`.
- **Scripts d’espeyu pa Termux:** tan en `scripts/` col sufixu `.termux.sh`:

```bash
export GITLAB_TOKEN="el-to-token-de-gitlab"
./scripts/mirror-to-gitlab.termux.sh
export GH_TOKEN="el-to-token-de-github"
./scripts/mirror-to-github.termux.sh
```

- Los scripts `.sh` orixinales tamién funcionen en Termux. Si una ferramienta rique escritoriu, usa `proot-distro install ubuntu`.


## Versión de Windows (.NET)

L’espeyu tamién ta implementáu en C#/.NET 10 en `dotnet/MirrorNet`:

```powershell
cd dotnet\MirrorNet
dotnet publish -c Release -r win-x64 --self-contained false
$env:GITLAB_TOKEN = "el-to-token-de-gitlab"
.\bin\Release\net10.0\win-x64\publish\MirrorNet.exe --to=gitlab
$env:GH_TOKEN = "el-to-token-de-github"
.\bin\Release\net10.0\win-x64\publish\MirrorNet.exe --to=github
```

Los repositorios de destino vienen configuraos en `mirror.json`; tamién puedes indicar `--repo=owner/name.git`.
