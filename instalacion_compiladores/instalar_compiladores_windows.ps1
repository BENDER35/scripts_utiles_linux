<#
.SYNOPSIS
    Script de instalación de compiladores, intérpretes y herramientas para Windows.
.DESCRIPTION
    Instala herramientas de compilación y lenguajes mediante Windows Package Manager (winget).
.NOTES
    Ejecutar en PowerShell como Administrador:
    Set-ExecutionPolicy Bypass -Scope Process -Force; .\instalar_compiladores_windows.ps1
#>

# Asegurar privilegios de Administrador
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Warning "Por favor, ejecuta este script abriendo PowerShell como Administrador."
    exit 1
}

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " Instalación de Compiladores e Intérpretes en Windows     " -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

# Comprobar disponibilidad de winget
if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Error "El comando 'winget' no está disponible. Asegúrate de tener Windows 10/11 actualizado o instala 'App Installer' desde la Microsoft Store."
    exit 1
}

$packages = @(
    # C / C++ y Herramientas de Compilación
    @{ Id = "Microsoft.VisualStudio.2022.BuildTools"; Name = "Visual Studio 2022 Build Tools (MSVC, C++)" },
    @{ Id = "LLVM.LLVM"; Name = "Clang / LLVM" },
    @{ Id = "Kitware.CMake"; Name = "CMake" },
    @{ Id = "Ninja-build.Ninja"; Name = "Ninja Build System" },
    @{ Id = "MSYS2.MSYS2"; Name = "MSYS2 (MinGW-w64 GCC/G++ para Windows)" },

    # Rust
    @{ Id = "Rustlang.Rustup"; Name = "Rust & Cargo (rustup)" },

    # Go (Golang)
    @{ Id = "GoLang.Go"; Name = "Go (Golang)" },

    # Python
    @{ Id = "Python.Python.3.12"; Name = "Python 3 & Pip" },

    # Node.js & JavaScript/TypeScript
    @{ Id = "OpenJS.NodeJS.LTS"; Name = "Node.js LTS (npm)" },

    # Java (JDK)
    @{ Id = "EclipseAdoptium.Temurin.21.JDK"; Name = "Java JDK 21 (Temurin OpenJDK - javac)" },

    # .NET SDK (C#, F#, VB)
    @{ Id = "Microsoft.DotNet.SDK.8"; Name = ".NET 8 SDK" },

    # PHP & Ruby
    @{ Id = "PHP.PHP.8.3"; Name = "PHP CLI" },
    @{ Id = "RubyInstallerTeam.RubyWithDevKit.3.3"; Name = "Ruby con DevKit" },

    # Control de versiones
    @{ Id = "Git.Git"; Name = "Git para Windows" }
)

foreach ($pkg in $packages) {
    Write-Host "`n--> Instalando: $($pkg.Name) [$($pkg.Id)]..." -ForegroundColor Yellow
    winget install --id $($pkg.Id) --silent --accept-source-agreements --accept-package-agreements
    if ($LASTEXITCODE -eq 0) {
        Write-Host "[OK] $($pkg.Name) instalado correctamente." -ForegroundColor Green
    } else {
        Write-Warning "Hubo un aviso o ya estaba instalado: $($pkg.Name) (Código: $LASTEXITCODE)"
    }
}

# Actualizar variables de entorno en la sesión actual
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

# Instalar TypeScript de forma global mediante npm (si Node está presente)
if (Get-Command npm -ErrorAction SilentlyContinue) {
    Write-Host "`n--> Instalando TypeScript y herramientas globales de Node..." -ForegroundColor Yellow
    npm install -g typescript ts-node @babel/core @babel/cli @babel/preset-env
}

Write-Host "`n==========================================================" -ForegroundColor Green
Write-Host "¡Instalación en Windows finalizada!" -ForegroundColor Green
Write-Host "Reinicia la terminal de PowerShell para recargar todas las rutas de entorno (PATH)." -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Green
