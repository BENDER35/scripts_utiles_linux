#!/usr/bin/env bash
# ==============================================================================
# Script de instalación de compiladores, intérpretes y herramientas de desarrollo
# Plataforma: Linux (Ubuntu / Debian y derivados)
# Incluye compiladores nativos para Linux y compilación cruzada hacia Windows.
# ==============================================================================

set -euo pipefail

# Colores para salida de terminal
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log_info()  { echo -e "${BLUE}[INFO]${NC} $1"; }
log_ok()    { echo -e "${GREEN}[OK]${NC} $1"; }
log_warn()  { echo -e "${YELLOW}[AVISO]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

if [ "$EUID" -ne 0 ]; then
    log_error "Este script debe ejecutarse con privilegios de superusuario."
    echo "Uso: sudo bash $0"
    exit 1
fi

export DEBIAN_FRONTEND=noninteractive

echo "=========================================================="
echo " Instalación completa de Compiladores e Intérpretes"
echo " (Linux nativo + Compilación cruzada para Windows)"
echo "=========================================================="

log_info "Actualizando listas de paquetes del sistema..."
apt-get update -y

log_info "Instalando dependencias básicas y utilidades previas..."
apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    wget \
    gnupg \
    software-properties-common \
    lsb-release \
    apt-transport-https

# ------------------------------------------------------------------------------
# 1. C / C++ (Linux Nativo) & Ensamblador
# ------------------------------------------------------------------------------
log_info "Instalando C/C++ nativo (GCC, G++, Clang, LLVM) y herramientas de build..."
apt-get install -y \
    build-essential \
    gcc \
    g++ \
    clang \
    llvm \
    lld \
    make \
    cmake \
    ninja-build \
    autoconf \
    automake \
    libtool \
    pkg-config \
    gdb \
    valgrind \
    nasm \
    yasm

# ------------------------------------------------------------------------------
# 2. Compilación Cruzada hacia Windows (C / C++)
# ------------------------------------------------------------------------------
log_info "Instalando MinGW-w64 (para compilar binarios .exe/.dll de Windows desde Linux)..."
apt-get install -y \
    mingw-w64 \
    mingw-w64-tools \
    mingw-w64-common

# ------------------------------------------------------------------------------
# 3. Go (Golang) - Soporta Linux y Windows de forma nativa
# ------------------------------------------------------------------------------
log_info "Instalando Go (Golang)..."
apt-get install -y golang-go

# ------------------------------------------------------------------------------
# 4. Rust & Cargo (Nativo Linux + Target para Windows)
# ------------------------------------------------------------------------------
log_info "Configurando Rust & Cargo..."
REAL_USER="${SUDO_USER:-$USER}"
USER_HOME=$(eval echo "~$REAL_USER")

if ! command -v rustc &> /dev/null; then
    log_info "Descargando e instalando rustup para el usuario $REAL_USER..."
    su - "$REAL_USER" -c "curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y"
    # Añadir target para compilar ejecutables de Windows desde Linux con Rust
    su - "$REAL_USER" -c "source ~/.cargo/env && rustup target add x86_64-pc-windows-gnu"
else
    log_ok "Rust ya se encuentra instalado. Añadiendo target de Windows..."
    su - "$REAL_USER" -c "rustup target add x86_64-pc-windows-gnu || true"
fi

# ------------------------------------------------------------------------------
# 5. Python 3 (Intérprete, gestor y compiladores bytecode)
# ------------------------------------------------------------------------------
log_info "Instalando Python 3, pip y herramientas de entorno..."
apt-get install -y \
    python3 \
    python3-dev \
    python3-pip \
    python3-venv \
    python-is-python3

# ------------------------------------------------------------------------------
# 6. Node.js & TypeScript (JavaScript / TypeScript)
# ------------------------------------------------------------------------------
log_info "Instalando Node.js, npm y TypeScript..."
apt-get install -y nodejs npm
npm install -g typescript ts-node esbuild @babel/core @babel/cli @babel/preset-env || log_warn "Aviso al instalar paquetes globales de npm"

# ------------------------------------------------------------------------------
# 7. Java / Kotlin / Scala (JDK)
# ------------------------------------------------------------------------------
log_info "Instalando OpenJDK (Java Compiler - javac)..."
apt-get install -y default-jdk maven gradle

# ------------------------------------------------------------------------------
# 8. .NET SDK (C#, F#, VB.NET)
# ------------------------------------------------------------------------------
log_info "Instalando .NET SDK..."
apt-get install -y dotnet-sdk-8.0 || apt-get install -y dotnet-sdk-7.0 || apt-get install -y dotnet-sdk-6.0 || log_warn ".NET SDK no disponible directamente en repositorios predeterminados; se puede instalar mediante script de Microsoft."

# ------------------------------------------------------------------------------
# 9. Otros Lenguajes de Scripting y Compilados
# ------------------------------------------------------------------------------
log_info "Instalando PHP, Ruby, Perl y Lua..."
apt-get install -y \
    php-cli \
    ruby-full \
    perl \
    lua5.4

# ------------------------------------------------------------------------------
# 10. Wine (Para probar y ejecutar binarios de Windows en Linux)
# ------------------------------------------------------------------------------
is_winehq_installed() {
    dpkg -l 2>/dev/null | grep -qE '^ii\s+winehq-(stable|devel|staging)\b'
}

is_repo_wine_installed() {
    if ! is_winehq_installed; then
        if command -v wine >/dev/null 2>&1 || dpkg -l 2>/dev/null | grep -qE '^ii\s+(wine|wine64|wine32)\b'; then
            return 0
        fi
    fi
    return 1
}

ask_prompt() {
    local prompt_msg="$1"
    local default_ans="$2"
    local user_ans=""
    if [ -t 0 ]; then
        read -r -p "$prompt_msg" user_ans
    elif [ -e /dev/tty ]; then
        read -r -p "$prompt_msg" user_ans < /dev/tty
    else
        user_ans="$default_ans"
    fi
    echo "${user_ans:-$default_ans}"
}

install_winehq() {
    log_info "Configurando repositorio oficial de WineHQ..."
    dpkg --add-architecture i386 || true
    mkdir -pm755 /etc/apt/keyrings
    if [ ! -f /etc/apt/keyrings/winehq-archive.key ]; then
        wget -qO /etc/apt/keyrings/winehq-archive.key https://dl.winehq.org/wine-builds/winehq.key
    fi

    CODENAME=$(lsb_release -cs 2>/dev/null || (. /etc/os-release && echo "${VERSION_CODENAME:-noble}"))
    SOURCES_URL="https://dl.winehq.org/wine-builds/ubuntu/dists/${CODENAME}/winehq-${CODENAME}.sources"
    if curl -sI "$SOURCES_URL" | grep -q "200"; then
        wget -qNP /etc/apt/sources.list.d/ "$SOURCES_URL"
    else
        cat <<EOF > "/etc/apt/sources.list.d/winehq-${CODENAME}.sources"
Types: deb
URIs: https://dl.winehq.org/wine-builds/ubuntu
Suites: ${CODENAME}
Components: main
Architectures: amd64 i386
Signed-By: /etc/apt/keyrings/winehq-archive.key
EOF
    fi

    log_info "Actualizando repositorios para WineHQ..."
    apt-get update -y

    log_info "Instalando WineHQ..."
    if apt-get install -y --install-recommends winehq-stable; then
        log_ok "WineHQ (versión Stable) instalado con éxito."
    elif apt-get install -y --install-recommends winehq-devel; then
        log_ok "WineHQ (versión Devel) instalado con éxito."
    elif apt-get install -y --install-recommends winehq-staging; then
        log_ok "WineHQ (versión Staging) instalado con éxito."
    else
        log_error "No se pudo instalar WineHQ automáticamente."
    fi
}

install_repo_wine() {
    log_info "Instalando Wine desde los repositorios de la distribución..."
    dpkg --add-architecture i386 || true
    apt-get update -y
    apt-get install -y wine || apt-get install -y wine64 || log_warn "No se pudo instalar Wine desde los repositorios."
    log_ok "Wine de los repositorios del sistema instalado con éxito."
}

switch_repo_to_winehq() {
    log_info "Desinstalando paquetes de Wine del repositorio de la distribución para evitar conflictos..."
    apt-get remove -y --purge wine wine64 wine32 wine-stable 2>/dev/null || true
    apt-get autoremove -y || true
    install_winehq
}

log_info "Comprobando estado de instalación de Wine..."
if is_winehq_installed; then
    log_ok "Se detectó que ya está instalado Wine desde la página oficial de WineHQ. Continuando sin modificaciones..."
elif is_repo_wine_installed; then
    log_warn "Se detectó que está instalado Wine desde los repositorios de la distribución."
    echo ""
    echo "=========================================================="
    echo " Opciones para Wine:"
    echo "  [1] Cambiar a la versión de la página oficial de Wine (WineHQ)"
    echo "  [2] Mantener la versión de la distro y continuar instalando"
    echo "=========================================================="
    RESP=$(ask_prompt "Selecciona una opción [1/2] (por defecto: 2): " "2")
    case "$RESP" in
        1)
            switch_repo_to_winehq
            ;;
        *)
            log_info "Manteniendo Wine de la distro. Continuando con la instalación..."
            ;;
    esac
else
    echo ""
    echo "=========================================================="
    echo " Opciones para instalar Wine:"
    echo "  [1] Página oficial de Wine (WineHQ - recomendado, versión más reciente)"
    echo "  [2] Repositorios del sistema de la distribución"
    echo "  [3] Omitir instalación de Wine"
    echo "=========================================================="
    RESP=$(ask_prompt "¿Qué versión deseas instalar? [1/2/3] (por defecto: 1): " "1")
    case "$RESP" in
        1)
            install_winehq
            ;;
        2)
            install_repo_wine
            ;;
        *)
            log_info "Omitiendo instalación de Wine."
            ;;
    esac
fi

echo ""
echo "=========================================================="
log_ok "¡Instalación completada con éxito!"
echo "=========================================================="
echo "Compiladores e intérpretes disponibles:"
echo " - C/C++ Linux: gcc, g++, clang, make, cmake, ninja"
echo " - C/C++ Windows (cross): x86_64-w64-mingw32-gcc, i686-w64-mingw32-gcc"
echo " - Rust: rustc, cargo (target Windows x86_64-pc-windows-gnu incluido)"
echo " - Go: go (usa GOOS=windows go build para generar .exe)"
echo " - Python: python3, pip"
echo " - Node / TypeScript / Babel: node, npm, tsc, ts-node, babel"
echo " - Java: javac, java, jar, maven, gradle"
echo " - .NET / C#: dotnet"
echo " - Scripting: php, ruby, perl, lua"
echo "=========================================================="
