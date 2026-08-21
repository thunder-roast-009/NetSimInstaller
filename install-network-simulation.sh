#!/usr/bin/env bash

# ============================================================
# NS-3 + NetAnim Complete Ubuntu Installer
# ============================================================
#
# Installs:
#   - ns-3.48
#   - NetAnim
#   - Qt5 development libraries
#   - CMake / Ninja
#   - GCC/G++
#   - Python 3
#   - Git
#   - tcpdump
#   - SQLite
#   - libxml2
#   - Wireshark
#   - debugging/development tools
#
# Creates global commands:
#   ns3
#   netanim
#
# Installation directory:
#   ~/network-simulation/
#
# Existing ns-3/NetAnim directories are backed up rather
# than blindly deleted.
#
# NS-2/NAM packages are removed, but general development
# packages are NOT purged.
# ============================================================

set -Eeuo pipefail

# ------------------------------------------------------------
# Colors
# ------------------------------------------------------------

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# ------------------------------------------------------------
# Functions
# ------------------------------------------------------------

log() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

success() {
    echo -e "${GREEN}[ OK ]${NC} $1"
}

warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

section() {
    echo
    echo -e "${CYAN}============================================================${NC}"
    echo -e "${CYAN}$1${NC}"
    echo -e "${CYAN}============================================================${NC}"
    echo
}

die() {
    error "$1"
    exit 1
}

cleanup_on_error() {
    echo
    error "Installation failed."
    error "Check the error above."
    exit 1
}

trap cleanup_on_error ERR

# ------------------------------------------------------------
# Basic checks
# ------------------------------------------------------------

section "Checking operating system"

if [[ "${EUID}" -eq 0 ]]; then
    die "Do not run this script directly as root. Run it as your normal Ubuntu user."
fi

if [[ ! -f /etc/os-release ]]; then
    die "Cannot determine operating system."
fi

source /etc/os-release

if [[ "${ID:-}" != "ubuntu" ]]; then
    warn "This script was designed for Ubuntu."
    warn "Detected: ${PRETTY_NAME:-unknown}"
fi

log "Operating system: ${PRETTY_NAME:-unknown}"
log "User: ${USER}"
log "Home: ${HOME}"

# ------------------------------------------------------------
# Detect architecture
# ------------------------------------------------------------

ARCH="$(dpkg --print-architecture)"

log "Architecture: ${ARCH}"

if [[ "${ARCH}" != "amd64" && "${ARCH}" != "arm64" ]]; then
    warn "Architecture ${ARCH} has not been tested by this script."
fi

# ------------------------------------------------------------
# Disk space
# ------------------------------------------------------------

section "Checking disk space"

AVAILABLE_GB="$(df -BG "${HOME}" | awk 'NR==2 {gsub("G","",$4); print $4}')"

log "Available disk space: ${AVAILABLE_GB} GB"

if (( AVAILABLE_GB < 10 )); then
    warn "Less than 10 GB free space is available."
    warn "ns-3 compilation can require several GB of disk space."
fi

# ------------------------------------------------------------
# Remove NS-2/NAM only
# ------------------------------------------------------------

section "Removing old NS-2 / NAM packages"

sudo apt-get update

# Do NOT purge general development packages.
# Only remove old NS-2/NAM packages if they exist.

if dpkg-query -W -f='${Status}\n' ns2 2>/dev/null | grep -q "install ok installed"; then
    log "Removing ns2..."
    sudo apt-get remove --purge -y ns2 || true
else
    log "ns2 package is not installed."
fi

if dpkg-query -W -f='${Status}\n' nam 2>/dev/null | grep -q "install ok installed"; then
    log "Removing nam..."
    sudo apt-get remove --purge -y nam || true
else
    log "nam package is not installed."
fi

sudo apt-get autoremove --purge -y

# ------------------------------------------------------------
# Remove old manually installed NS-2/NAM binaries
# ------------------------------------------------------------

section "Checking old manually installed NS-2/NAM binaries"

for binary in ns nam ns2; do

    if [[ -e "/usr/local/bin/${binary}" ]]; then
        warn "Found /usr/local/bin/${binary}"

        read -r -p \
            "Remove /usr/local/bin/${binary}? [y/N]: " answer

        if [[ "${answer}" =~ ^[Yy]$ ]]; then
            sudo rm -f "/usr/local/bin/${binary}"
            success "Removed /usr/local/bin/${binary}"
        else
            warn "Keeping /usr/local/bin/${binary}"
        fi
    fi

done

# ------------------------------------------------------------
# Install dependencies
# ------------------------------------------------------------

section "Installing system dependencies"

sudo apt-get update

PACKAGES=(
    build-essential
    g++
    gcc
    make
    python3
    python3-dev
    python3-pip
    python3-setuptools
    pkg-config

    cmake
    ninja-build

    git
    wget
    curl
    unzip
    tar
    bzip2

    qtbase5-dev
    qtchooser
    qt5-qmake
    qtbase5-dev-tools

    tcpdump

    sqlite3
    libsqlite3-dev

    libxml2
    libxml2-dev

    gdb
    valgrind
    ccache

    pkg-config

    wireshark
)

log "Installing required packages..."

sudo DEBIAN_FRONTEND=noninteractive apt-get install -y "${PACKAGES[@]}"

success "System dependencies installed."

# ------------------------------------------------------------
# Versions
# ------------------------------------------------------------

NS3_VERSION="3.48"

INSTALL_ROOT="${HOME}/network-simulation"
NS3_DIR="${INSTALL_ROOT}/ns-${NS3_VERSION}"
NETANIM_DIR="${INSTALL_ROOT}/netanim"

BIN_DIR="${HOME}/.local/bin"

mkdir -p "${INSTALL_ROOT}"
mkdir -p "${BIN_DIR}"

# ------------------------------------------------------------
# Backup existing installation
# ------------------------------------------------------------

section "Preparing network-simulation directory"

backup_existing() {

    local target="$1"

    if [[ -e "${target}" ]]; then

        local timestamp
        timestamp="$(date +%Y%m%d-%H%M%S)"

        local backup="${target}.backup-${timestamp}"

        warn "Existing directory found:"
        warn "${target}"

        log "Moving existing directory to:"
        log "${backup}"

        mv "${target}" "${backup}"

        success "Existing directory backed up."

    fi
}

backup_existing "${NS3_DIR}"
backup_existing "${NETANIM_DIR}"

# ------------------------------------------------------------
# Download NS-3
# ------------------------------------------------------------

section "Downloading NS-3 ${NS3_VERSION}"

cd "${INSTALL_ROOT}"

NS3_ARCHIVE="ns-${NS3_VERSION}.tar.bz2"
NS3_URL="https://www.nsnam.org/releases/${NS3_ARCHIVE}"

if [[ ! -f "${NS3_ARCHIVE}" ]]; then

    log "Downloading:"
    log "${NS3_URL}"

    wget -O "${NS3_ARCHIVE}" "${NS3_URL}"

else

    log "NS-3 archive already exists."
fi

# ------------------------------------------------------------
# Extract NS-3
# ------------------------------------------------------------

section "Extracting NS-3"

tar -xjf "${NS3_ARCHIVE}"

if [[ ! -d "${NS3_DIR}" ]]; then
    die "NS-3 directory was not created: ${NS3_DIR}"
fi

success "NS-3 source extracted."

# ------------------------------------------------------------
# Configure NS-3
# ------------------------------------------------------------

section "Configuring NS-3"

cd "${NS3_DIR}"

./ns3 configure \
    --enable-examples \
    --enable-tests

success "NS-3 configuration completed."

# ------------------------------------------------------------
# Build NS-3
# ------------------------------------------------------------

section "Building NS-3"

log "Using $(nproc) CPU cores."

./ns3 build -j"$(nproc)"

success "NS-3 build completed."

# ------------------------------------------------------------
# Verify NS-3
# ------------------------------------------------------------

section "Testing NS-3"

log "Running hello-simulator..."

HELLO_OUTPUT="$(./ns3 run hello-simulator 2>&1)"

echo "${HELLO_OUTPUT}"

if echo "${HELLO_OUTPUT}" | grep -qi "hello"; then
    success "NS-3 hello-simulator test passed."
else
    warn "hello-simulator did not produce the expected text."
    warn "NS-3 may still be installed correctly."
fi

# ------------------------------------------------------------
# Build NetAnim
# ------------------------------------------------------------

section "Downloading NetAnim"

cd "${INSTALL_ROOT}"

git clone https://gitlab.com/nsnam/netanim.git "${NETANIM_DIR}"

success "NetAnim source downloaded."

# ------------------------------------------------------------
# Build NetAnim
# ------------------------------------------------------------

section "Building NetAnim"

cd "${NETANIM_DIR}"

mkdir -p build

cd build

cmake ..

cmake --build . -j"$(nproc)"

# ------------------------------------------------------------
# Locate NetAnim executable
# ------------------------------------------------------------

section "Locating NetAnim executable"

NETANIM_BINARY=""

if [[ -x "${NETANIM_DIR}/build/netanim" ]]; then
    NETANIM_BINARY="${NETANIM_DIR}/build/netanim"

elif [[ -x "${NETANIM_DIR}/build/bin/netanim" ]]; then
    NETANIM_BINARY="${NETANIM_DIR}/build/bin/netanim"

elif [[ -x "${NETANIM_DIR}/build/NetAnim" ]]; then
    NETANIM_BINARY="${NETANIM_DIR}/build/NetAnim"

elif [[ -x "${NETANIM_DIR}/build/bin/NetAnim" ]]; then
    NETANIM_BINARY="${NETANIM_DIR}/build/bin/NetAnim"

fi

if [[ -z "${NETANIM_BINARY}" ]]; then

    warn "NetAnim executable was not found in the expected locations."

    log "Searching entire NetAnim tree..."

    FOUND="$(find "${NETANIM_DIR}" \
        -type f \
        \( -name netanim -o -name NetAnim \) \
        -perm -111 \
        2>/dev/null | head -n 1 || true)"

    if [[ -n "${FOUND}" ]]; then
        NETANIM_BINARY="${FOUND}"
    fi
fi

if [[ -z "${NETANIM_BINARY}" ]]; then
    die "NetAnim build completed but executable could not be located."
fi

success "NetAnim found:"
success "${NETANIM_BINARY}"

# ------------------------------------------------------------
# Create global commands
# ------------------------------------------------------------

section "Creating global commands"

# ns3 launcher
ln -sfn "${NS3_DIR}/ns3" "${BIN_DIR}/ns3"

# NetAnim launcher
ln -sfn "${NETANIM_BINARY}" "${BIN_DIR}/netanim"

success "Created:"
success "${BIN_DIR}/ns3"
success "${BIN_DIR}/netanim"

# ------------------------------------------------------------
# Configure PATH
# ------------------------------------------------------------

section "Configuring PATH"

PATH_LINE='export PATH="$HOME/.local/bin:$PATH"'

if ! grep -Fxq "${PATH_LINE}" "${HOME}/.bashrc" 2>/dev/null; then
    echo "${PATH_LINE}" >> "${HOME}/.bashrc"
    log "Added ~/.local/bin to ~/.bashrc"
else
    log "~/.local/bin already exists in ~/.bashrc"
fi

export PATH="${BIN_DIR}:${PATH}"

success "PATH configured."

# ------------------------------------------------------------
# Verify global commands
# ------------------------------------------------------------

section "Verifying global commands"

if command -v ns3 >/dev/null 2>&1; then
    success "ns3 command:"
    command -v ns3
else
    warn "ns3 command not found in current shell."
fi

if command -v netanim >/dev/null 2>&1; then
    success "netanim command:"
    command -v netanim
else
    warn "netanim command not found in current shell."
fi

# ------------------------------------------------------------
# Verify compiler
# ------------------------------------------------------------

section "Compiler verification"

g++ --version | head -n 1
cmake --version | head -n 1
ninja --version
python3 --version
qmake --version

# ------------------------------------------------------------
# Verify Qt
# ------------------------------------------------------------

section "Qt verification"

if command -v qmake >/dev/null 2>&1; then
    success "Qt/qmake detected."
else
    warn "qmake was not found."
fi

# ------------------------------------------------------------
# Verify NetAnim executable
# ------------------------------------------------------------

section "NetAnim binary verification"

ls -lh "${NETANIM_BINARY}"

file "${NETANIM_BINARY}" || true

if [[ -x "${NETANIM_BINARY}" ]]; then
    success "NetAnim executable is valid and executable."
else
    die "NetAnim executable is not executable."
fi

# ------------------------------------------------------------
# Verify NS-3 binary
# ------------------------------------------------------------

section "NS-3 verification"

ls -lh "${NS3_DIR}/ns3"

if [[ -x "${NS3_DIR}/ns3" ]]; then
    success "NS-3 launcher is executable."
else
    die "NS-3 launcher is missing or not executable."
fi

# ------------------------------------------------------------
# Create a simple test simulation
# ------------------------------------------------------------

section "Creating NS-3 verification simulation"

TEST_FILE="${NS3_DIR}/scratch/install-test.cc"

cat > "${TEST_FILE}" <<'EOF'
#include "ns3/core-module.h"

using namespace ns3;

int
main(int argc, char* argv[])
{
    CommandLine cmd;
    cmd.Parse(argc, argv);

    NS_LOG_UNCOND("NS-3 installation test: SUCCESS");

    Simulator::Stop(Seconds(1.0));
    Simulator::Run();
    Simulator::Destroy();

    return 0;
}
EOF

cd "${NS3_DIR}"

./ns3 run install-test

success "Custom NS-3 compilation/runtime test passed."

# ------------------------------------------------------------
# Create NetAnim XML test
# ------------------------------------------------------------

section "Testing NetAnim-compatible XML generation"

ANIM_TEST_FILE="${NS3_DIR}/scratch/netanim-test.cc"

cat > "${ANIM_TEST_FILE}" <<'EOF'
#include "ns3/core-module.h"
#include "ns3/network-module.h"
#include "ns3/netanim-module.h"

using namespace ns3;

int
main(int argc, char* argv[])
{
    CommandLine cmd;
    cmd.Parse(argc, argv);

    NodeContainer nodes;
    nodes.Create(3);

    AnimationInterface anim("netanim-test.xml");

    anim.SetConstantPosition(nodes.Get(0), 10.0, 30.0);
    anim.SetConstantPosition(nodes.Get(1), 50.0, 30.0);
    anim.SetConstantPosition(nodes.Get(2), 90.0, 30.0);

    Simulator::Stop(Seconds(1.0));
    Simulator::Run();
    Simulator::Destroy();

    return 0;
}
EOF

./ns3 run netanim-test

if [[ -f "${NS3_DIR}/netanim-test.xml" ]]; then
    success "NetAnim XML generation test passed."
else
    die "NetAnim XML file was not generated."
fi

# ------------------------------------------------------------
# Remove temporary tests
# ------------------------------------------------------------

rm -f "${TEST_FILE}"
rm -f "${ANIM_TEST_FILE}"

# Keep generated XML as a useful test artifact.

# ------------------------------------------------------------
# Check optional modules
# ------------------------------------------------------------

section "Checking NS-3 configuration"

cd "${NS3_DIR}"

./ns3 show_config 2>/dev/null || true

# ------------------------------------------------------------
# Final report
# ------------------------------------------------------------

section "INSTALLATION COMPLETE"

echo -e "${GREEN}"
echo "============================================================"
echo " NS-3 + NetAnim installation completed successfully"
echo "============================================================"
echo -e "${NC}"

echo
echo "Installation directory:"
echo "  ${INSTALL_ROOT}"
echo

echo "NS-3:"
echo "  ${NS3_DIR}"
echo

echo "NetAnim:"
echo "  ${NETANIM_BINARY}"
echo

echo "Global commands:"
echo "  ns3"
echo "  netanim"
echo

echo "Test XML:"
echo "  ${NS3_DIR}/netanim-test.xml"
echo

echo "Try:"
echo
echo "  source ~/.bashrc"
echo
echo "  ns3 run hello-simulator"
echo
echo "  netanim"
echo

echo "Then open:"
echo
echo "  ${NS3_DIR}/netanim-test.xml"
echo

echo "For simulations:"
echo
echo "  cd ${NS3_DIR}"
echo "  nano scratch/congestion.cc"
echo "  ns3 build"
echo "  ns3 run congestion"
echo "  netanim"
echo

echo -e "${GREEN}Everything is ready.${NC}"
