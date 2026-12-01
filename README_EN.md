# Scripts de Reparación y Mantenimiento del Sistema / System Repair & Maintenance Scripts

[Español](README.md) · [English](README_EN.md) · [Bable/Asturianu](README_AST.md) · [Guía ES](GUIA_DIDACTICA.md) · [Guía EN](GUIA_DIDACTICA_EN.md) · [Guía AST](GUIA_DIDACTICA_AST.md)

> Documentation available in Spanish, English and Asturian (bable).

## Description

Ubicación / Path: /home/bender/Descargas/scriptsreparacion/

## Main files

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


## Requirements

- Git and a Bash terminal (Linux, macOS or WSL).
- Python 3 or PowerShell depending on the script.
- Execute permission: `chmod +x *.sh`.

## Installation

```bash
git clone https://github.com/BENDER35/scripts_utiles_linux.git
cd scripts_utiles_linux
chmod +x *.sh scripts/*.sh 2>/dev/null || true
```

## Usage

```bash
| Categoría | Script | Privilegio / Entorno | Descripción Breve |
| :--- | :--- | :---: | :--- |
| **activacion_windows** | `MAS_AIO.cmd` | Administrador (Windows) | Script All-in-One de activación para Windows y Office (Microsoft Activation Scripts). |
| **desinstalacion_software** | `eliminar_software_menores.sh` | Root (`sudo`) | Detección y purga profunda de software infantil/educativo en apt, flatpak, snap, pacstall, brew, npm. |
| **dpkg_apt** | `apt_check.py` | Usuario / Root | Diagnóstico rápido de dependencias, repositorios PPA y conflictos en servicios APT. |
| **dpkg_apt** | `reparar_dpkg.sh` | Root (`sudo`) | Elimina bloqueos, repara dependencias y purga paquetes en estado residual (`rc`). |
```

Run `--help` to see the actual options.

## Automatic mirror

Bidirectional synchronization GitHub ↔ GitLab using GitHub Actions and GitLab CI. Tokens are stored as secrets (`GITLAB_TOKEN` on GitHub, `GH_TOKEN` on GitLab).

- GitHub: `BENDER35/scripts_utiles_linux`
- GitLab: `BENDER_5000/scripts_utiles_linux`

To force a manual sync, run `scripts/mirror-to-gitlab.sh` or `scripts/mirror-to-github.sh`.

## License

See the `LICENSE` file in the repository.

## Windows usage

- **WSL2 (recommended):** run `wsl --install`, open Ubuntu and use the `.sh` scripts as on Linux.
- **Native PowerShell:** the mirror scripts have `.ps1` versions in `scripts/`:

```powershell
$env:GITLAB_TOKEN = "your-gitlab-token"
.\scripts\mirror-to-gitlab.ps1
$env:GH_TOKEN = "your-github-token"
.\scripts\mirror-to-github.ps1
```

- If the main script is Bash-only, run it from WSL or Git Bash.


## Android usage

- **Termux (recommended):** install Termux from F-Droid, run `pkg update && pkg install git openssh`, then clone the repository with `git clone <url>`.
- **Termux mirror scripts:** available in `scripts/` with the `.termux.sh` suffix:

```bash
export GITLAB_TOKEN="your-gitlab-token"
./scripts/mirror-to-gitlab.termux.sh
export GH_TOKEN="your-github-token"
./scripts/mirror-to-github.termux.sh
```

- The original `.sh` scripts also work in Termux. If a tool needs a desktop environment, use `proot-distro install ubuntu`.


## Windows (.NET) version

The mirror is also implemented in C#/.NET 10 under `dotnet/MirrorNet`:

```powershell
cd dotnet\MirrorNet
dotnet publish -c Release -r win-x64 --self-contained false
$env:GITLAB_TOKEN = "your-gitlab-token"
.\bin\Release\net10.0\win-x64\publish\MirrorNet.exe --to=gitlab
$env:GH_TOKEN = "your-github-token"
.\bin\Release\net10.0\win-x64\publish\MirrorNet.exe --to=github
```

Target repositories are preconfigured in `mirror.json`; you can also pass `--repo=owner/name.git`.
