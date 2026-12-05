# Didactic guide: Scripts de Reparación y Mantenimiento del Sistema / System Repair & Maintenance Scripts

[Español](README.md) · [English](README_EN.md) · [Bable/Asturianu](README_AST.md) · [Guía ES](GUIA_DIDACTICA.md) · [Guía EN](GUIA_DIDACTICA_EN.md) · [Guía AST](GUIA_DIDACTICA_AST.md)

## Goal

Learn how to use `activacion_windows/MAS_AIO.cmd` step by step, understand each option and verify the result.

## Before you start

Ubicación / Path: /home/bender/Descargas/scripts_reparacion/

## Step 1. Prepare the environment

```bash
git clone https://github.com/BENDER35/scripts_utiles_linux.git
cd scripts_utiles_linux
chmod +x activacion_windows/MAS_AIO.cmd
```

## Step 2. Test safely

Run the help or dry-run mode first (if available) and read the output:

```bash
./activacion_windows/MAS_AIO.cmd --help
```

## Step 3. Run a real case

| Category | Script | Privilege / Environment | Short description |
| :--- | :--- | :---: | :--- |
| **activacion_windows** | `MAS_AIO.cmd` | Administrator (Windows) | All-in-One activation script for Windows and Office (Microsoft Activation Scripts). |
| **desinstalacion_software** | `eliminar_software_menores.sh` | Root (`sudo`) | Deep detection and purge of child/educational software across apt, flatpak, snap, pacstall, brew and npm. |
| **dpkg_apt** | `apt_check.py` | User / Root | Quick diagnosis of dependencies, PPA repositories and APT service conflicts. |
| **dpkg_apt** | `reparar_dpkg.sh` | Root (`sudo`) | Removes locks, repairs dependencies and purges packages left in the `rc` state. |
| **nodejs_bun_npm** | `correcciones_root_bun_npm.sh` | Root (`sudo`) | Updates APT Node.js/npm and `/usr/local` globals, then fixes npm/Bun/nvm cache ownership. |
| **sistema_y_mantenimiento** | `corregir_errores_root.sh` | Root (`sudo`) | Fixes AnyDesk `PIDFile`, duplicate Android udev rules, `/var/crash`, Flatpak, dpkg/APT, initramfs and GRUB. |
| **sistema_y_mantenimiento** | `fix_system_logs_root.sh` | Root (`sudo`) | Repairs VirtualBox VNC ExtPack, apport, Postfix, spice-vdagent, journald, logrotate and APT permissions. |

### v2026.12.05 additions

- `nodejs_bun_npm/correcciones_root_bun_npm.sh` — updates Node.js/npm from APT, updates `/usr/local` global packages and restores ownership of `~/.npm`, `~/.bun` and `~/.config/nvm`.
- `sistema_y_mantenimiento/corregir_errores_root.sh` — consolidates Android udev rules, fixes AnyDesk, cleans crash dumps, repairs Flatpak/dpkg/APT and regenerates initramfs/GRUB.
- `sistema_y_mantenimiento/fix_system_logs_root.sh` — applies log-audit fixes (VirtualBox VNC, Postfix, spice-vdagent, journald, logrotate) and validates boot logs and GRUB syntax.
- Mirror fix: removed a stray brace in `scripts/mirror-to-github.sh` and its Termux variant, and validated GitLab → GitHub synchronization.

## Step 4. Verify

- Check the generated files and terminal output.
- Run `git status` to confirm no unexpected changes.
- If something fails, rerun with `--help` and review the requirements.

## Exercises

1. Run the script with each main option and note the differences.
2. Change one parameter and explain how the result changes.
3. Restore the initial state with `git checkout -- .`.

## Troubleshooting

| Symptom | Action |
|---|---|
| `Permission denied` | `chmod +x activacion_windows/MAS_AIO.cmd` |
| Missing Python module | `python3 -m pip install <module>` |
| Mirror not syncing | Check `GITLAB_TOKEN` / `GH_TOKEN` secrets |

## Glossary

- **script**: file with instructions to automate a task.
- **mirror**: identical copy of the repository on another platform.
- **dry-run**: simulation that changes nothing.

For more context: Ubicación / Path: /home/bender/Descargas/scripts_reparacion/.

## Appendix: Windows

1. Install WSL2 with `wsl --install` and work from the Ubuntu distribution.
2. To sync mirrors from PowerShell, set `GITLAB_TOKEN` or `GH_TOKEN` and run the corresponding `.ps1` in `scripts/`.
3. Verify with `git status` and `git ls-remote` on both platforms.


## Appendix: Android

1. Install Termux from F-Droid (not Google Play) and run `pkg update && pkg install git openssh`.
2. Clone the repository: `git clone <url> && cd <repo>`.
3. To sync mirrors from your phone, set `GITLAB_TOKEN` or `GH_TOKEN` and run `scripts/mirror-to-gitlab.termux.sh` or `scripts/mirror-to-github.termux.sh`.
4. Verify with `git status`, `git ls-remote` and by checking the changes on the other platform.


## Appendix: Windows (.NET) version

1. Install the .NET 10 SDK and open PowerShell in `dotnet/MirrorNet`.
2. Publish with `dotnet publish -c Release -r win-x64 --self-contained false`.
3. Set `GITLAB_TOKEN` or `GH_TOKEN` and run `MirrorNet.exe --to=gitlab` or `--to=github`.
4. The program checks every `git` exit code and reports failures.
