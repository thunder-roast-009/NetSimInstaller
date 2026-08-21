#!/usr/bin/env bash

# ============================================================
# NS-3 + NetAnim Complete Ubuntu Installation Script
#
# Target:
#   ns-3.48
#   NetAnim
#
# Installation directory:
#   ~/network-simulation
#
# Global commands:
#   ns3
#   netanim
#
# Tested conceptually for Ubuntu 24.04+
# ============================================================

set -Eeuo pipefail

# ------------------------------------------------------------
# COLORS
# ------------------------------------------------------------

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# ------------------------------------------------------------
# CONFIGURATION
# ------------------------------------------------------------

NS3_VERSION="3.48"

INSTALL_DIR="${HOME}/network-simulation"
NS3_DIR="${INSTALL_DIR}/ns-${NS3_VERSION}"
NETANIM_DIR="${INSTALL_DIR}/netanim"

NS3_ARCHIVE_URL="https://www.nsnam.org/releases/ns-allinone-${NS3_VERSION}.tar.bz2"

# ------------------------------------------------------------
# HELPER FUNCTIONS
# ------------------------------------------------------------

print_header()
{
    echo
    echo -e "${BLUE}============================================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}============================================================${NC}"
    echo
}

success()
{
    echo -e "${GREEN}[OK]${NC} $1"
}

info()
{
    echo -e "${CYAN}[INFO]${NC} $1"
}

warning()
{
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

error()
{
    echo -e "${RED}[ERROR]${NC} $1"
}

cleanup_on_error()
{
    error "Installation failed."
    error "The last command that failed was:"
    echo "    ${BASH_COMMAND}"
    echo
    error "Check the output above for the actual cause."
}

trap cleanup_on_error ERR

# ------------------------------------------------------------
# CHECK ROOT
# ------------------------------------------------------------

if [[ "${EUID}" -eq 0 ]]; then
    error "Do not run this script as root."
    echo
    echo "Run it as your normal Ubuntu user:"
    echo
    echo "    ./install-network-simulation.sh"
    echo
    exit 1
fi

# ------------------------------------------------------------
# SYSTEM INFORMATION
# ------------------------------------------------------------

print_header "SYSTEM INFORMATION"

if [[ -f /etc/os-release ]]; then
    source /etc/os-release

    echo "Distribution : ${PRETTY_NAME:-Unknown}"
    echo "Architecture : $(uname -m)"
    echo "Kernel       : $(uname -r)"
    echo "User         : ${USER}"
else
    warning "Could not determine operating system."
fi

echo

# ------------------------------------------------------------
# UPDATE SYSTEM
# ------------------------------------------------------------

print_header "UPDATING APT"

sudo apt update

success "APT package lists updated."

# ------------------------------------------------------------
# REMOVE ONLY OLD NS2 / NAM
# ------------------------------------------------------------

print_header "CLEANING OLD NS-2 / NAM INSTALLATION"

info "This script intentionally does NOT remove your existing ns-3 installation."
info "It only removes old NS-2/NAM packages if they exist."

NS2_PACKAGES=(
    ns2
    nam
)

for package in "${NS2_PACKAGES[@]}"; do
    if dpkg-query -W -f='${Status}' "$package" 2>/dev/null | grep -q "install ok installed"; then
        warning "Removing installed package: $package"
        sudo apt purge -y "$package"
    else
        info "$package is not installed."
    fi
done

sudo apt autoremove -y

success "Old NS-2/NAM cleanup completed."

# ------------------------------------------------------------
# INSTALL COMPILERS / BUILD TOOLS
# ------------------------------------------------------------

print_header "INSTALLING BUILD DEPENDENCIES"

sudo apt install -y \
    build-essential \
    g++ \
    gcc \
    make \
    cmake \
    ninja-build \
    pkg-config \
    git \
    mercurial \
    wget \
    curl \
    unzip \
    tar \
    bzip2 \
    python3 \
    python3-dev \
    python3-pip \
    python3-setuptools \
    python3-venv

success "Core build tools installed."

# ------------------------------------------------------------
# INSTALL NETANIM / QT5
# ------------------------------------------------------------

print_header "INSTALLING QT5 / NETANIM DEPENDENCIES"

sudo apt install -y \
    qtbase5-dev \
    qtchooser \
    qt5-qmake \
    qtbase5-dev-tools

success "Qt5 development environment installed."

# ------------------------------------------------------------
# INSTALL NETWORK ANALYSIS TOOLS
# ------------------------------------------------------------

print_header "INSTALLING NETWORK ANALYSIS TOOLS"

sudo apt install -y \
    tcpdump \
    wireshark \
    sqlite3 \
    libsqlite3-dev \
    libxml2 \
    libxml2-dev

success "Network analysis dependencies installed."

# ------------------------------------------------------------
# OPTIONAL / USEFUL NS-3 DEPENDENCIES
# ------------------------------------------------------------

print_header "INSTALLING ADDITIONAL NS-3 DEPENDENCIES"

sudo apt install -y \
    libeigen3-dev \
    libgsl-dev \
    libgslcblas0 \
    gsl-bin \
    libboost-all-dev

success "Additional ns-3 dependencies installed."

# ------------------------------------------------------------
# OPTIONAL MPI SUPPORT
# ------------------------------------------------------------

print_header "INSTALLING MPI SUPPORT"

sudo apt install -y \
    openmpi-bin \
    openmpi-common \
    openmpi-doc \
    libopenmpi-dev

success "MPI support installed."

# ------------------------------------------------------------
# VERIFY COMPILERS / TOOLS
# ------------------------------------------------------------

print_header "VERIFYING BUILD TOOLS"

echo "g++:"
g++ --version | head -n 1

echo

echo "cmake:"
cmake --version | head -n 1

echo

echo "ninja:"
ninja --version

echo

echo "python3:"
python3 --version

echo

echo "git:"
git --version

echo

echo "qmake:"
qmake --version

echo

success "Build tools verified."

# ------------------------------------------------------------
# CREATE INSTALLATION DIRECTORY
# ------------------------------------------------------------

print_header "PREPARING INSTALLATION DIRECTORY"

mkdir -p "${INSTALL_DIR}"

success "Installation directory:"
echo "    ${INSTALL_DIR}"

# ------------------------------------------------------------
# DOWNLOAD NS-3.48
# ------------------------------------------------------------

print_header "INSTALLING NS-3.${NS3_VERSION}"

cd "${INSTALL_DIR}"

if [[ -d "${NS3_DIR}" ]]; then

    warning "NS-3.${NS3_VERSION} already exists:"
    echo "    ${NS3_DIR}"

    read -r -p "Delete and reinstall NS-3.${NS3_VERSION}? [y/N]: " ANSWER

    if [[ "${ANSWER}" =~ ^[Yy]$ ]]; then
        rm -rf "${NS3_DIR}"
        success "Existing ns-3 directory removed."
    else
        info "Keeping existing ns-3 installation."
    fi
fi

# ------------------------------------------------------------
# DOWNLOAD / EXTRACT NS-3
# ------------------------------------------------------------

if [[ ! -d "${NS3_DIR}" ]]; then

    ARCHIVE="${INSTALL_DIR}/ns-allinone-${NS3_VERSION}.tar.bz2"

    if [[ ! -f "${ARCHIVE}" ]]; then

        info "Downloading ns-3.${NS3_VERSION}..."

        wget \
            --progress=bar:force \
            -O "${ARCHIVE}" \
            "${NS3_ARCHIVE_URL}"

        success "ns-3 archive downloaded."

    else

        info "ns-3 archive already exists."

    fi

    info "Extracting ns-3..."

    tar -xjf "${ARCHIVE}"

    success "ns-3 extracted."

    # The allinone archive normally contains ns-${VERSION}
    if [[ ! -d "${NS3_DIR}" ]]; then
        error "Could not find ${NS3_DIR} after extraction."
        exit 1
    fi

fi

cd "${NS3_DIR}"

success "Using ns-3 directory:"
echo "    ${NS3_DIR}"

# ------------------------------------------------------------
# CONFIGURE NS-3
# ------------------------------------------------------------

print_header "CONFIGURING NS-3"

info "Running ns-3 configure."

./ns3 configure \
    --enable-examples \
    --enable-tests

success "ns-3 configuration completed."

# ------------------------------------------------------------
# BUILD NS-3
# ------------------------------------------------------------

print_header "BUILDING NS-3"

CPU_COUNT="$(nproc)"

info "Detected ${CPU_COUNT} CPU threads."

./ns3 build -j "${CPU_COUNT}"

success "ns-3 build completed."

# ------------------------------------------------------------
# RUN NS-3 TEST SUITE
# ------------------------------------------------------------

print_header "RUNNING NS-3 TEST SUITE"

info "This may take a while."

./test.py

success "ns-3 test suite completed."

# ------------------------------------------------------------
# BASIC NS-3 EXAMPLE TEST
# ------------------------------------------------------------

print_header "RUNNING BASIC NS-3 EXAMPLE"

info "Running first example."

./ns3 run hello-simulator

success "Basic ns-3 example executed."

# ------------------------------------------------------------
# BUILD / INSTALL NETANIM
# ------------------------------------------------------------

print_header "INSTALLING NETANIM"

cd "${INSTALL_DIR}"

if [[ -d "${NETANIM_DIR}" ]]; then
    warning "NetAnim directory already exists."

    read -r -p "Delete and rebuild NetAnim? [y/N]: " ANSWER

    if [[ "${ANSWER}" =~ ^[Yy]$ ]]; then
        rm -rf "${NETANIM_DIR}"
        success "Existing NetAnim directory removed."
    else
        info "Keeping existing NetAnim source."
    fi
fi

if [[ ! -d "${NETANIM_DIR}" ]]; then

    info "Cloning NetAnim from the official nsnam repository."

    git clone \
        https://gitlab.com/nsnam/netanim.git \
        "${NETANIM_DIR}"

    success "NetAnim source downloaded."

fi

cd "${NETANIM_DIR}"

# ------------------------------------------------------------
# NETANIM BUILD
# ------------------------------------------------------------

print_header "BUILDING NETANIM"

rm -rf build

mkdir -p build

cd build

cmake ..

cmake --build . --parallel "$(nproc)"

success "NetAnim build completed."

# ------------------------------------------------------------
# FIND NETANIM EXECUTABLE
# ------------------------------------------------------------

print_header "LOCATING NETANIM EXECUTABLE"

NETANIM_BINARY=""

if [[ -x "${NETANIM_DIR}/build/netanim" ]]; then

    NETANIM_BINARY="${NETANIM_DIR}/build/netanim"

elif [[ -x "${NETANIM_DIR}/build/bin/netanim" ]]; then

    NETANIM_BINARY="${NETANIM_DIR}/build/bin/netanim"

else

    FOUND_NETANIM="$(find "${NETANIM_DIR}/build" \
        -type f \
        -name 'netanim' \
        -perm -111 \
        -print \
        -quit || true)"

    if [[ -n "${FOUND_NETANIM}" ]]; then
        NETANIM_BINARY="${FOUND_NETANIM}"
    fi

fi

if [[ -z "${NETANIM_BINARY}" ]]; then
    error "NetAnim executable could not be found."
    echo
    echo "Searching build directory:"
    find "${NETANIM_DIR}/build" -maxdepth 3 -type f -print
    exit 1
fi

success "NetAnim executable found:"
echo "    ${NETANIM_BINARY}"

# ------------------------------------------------------------
# CREATE GLOBAL COMMAND FOR NS3
# ------------------------------------------------------------

print_header "CREATING GLOBAL NS3 COMMAND"

sudo ln -sf \
    "${NS3_DIR}/ns3" \
    /usr/local/bin/ns3

success "Global ns3 command created."

# ------------------------------------------------------------
# CREATE GLOBAL COMMAND FOR NETANIM
# ------------------------------------------------------------

print_header "CREATING GLOBAL NETANIM COMMAND"

sudo ln -sf \
    "${NETANIM_BINARY}" \
    /usr/local/bin/netanim

success "Global netanim command created."

# ------------------------------------------------------------
# VERIFY GLOBAL COMMANDS
# ------------------------------------------------------------

print_header "VERIFYING GLOBAL COMMANDS"

echo "ns3 location:"
command -v ns3

echo

echo "netanim location:"
command -v netanim

echo

success "Global commands are available."

# ------------------------------------------------------------
# VERIFY NS3
# ------------------------------------------------------------

print_header "VERIFYING NS-3"

cd "${NS3_DIR}"

echo "NS-3 directory:"
pwd

echo

echo "NS-3 version information:"
./ns3 --version || true

echo

echo "Global ns3 command:"
ns3 --version || true

success "ns-3 command verified."

# ------------------------------------------------------------
# VERIFY NETANIM
# ------------------------------------------------------------

print_header "VERIFYING NETANIM"

echo "NetAnim executable:"
ls -lh "${NETANIM_BINARY}"

echo

echo "NetAnim command:"
command -v netanim

success "NetAnim command verified."

# ------------------------------------------------------------
# CREATE WORKSPACE
# ------------------------------------------------------------

print_header "CREATING SIMULATION WORKSPACE"

WORKSPACE="${INSTALL_DIR}/simulations"

mkdir -p "${WORKSPACE}"

mkdir -p \
    "${WORKSPACE}/xml" \
    "${WORKSPACE}/pcap" \
    "${WORKSPACE}/results" \
    "${WORKSPACE}/logs"

success "Simulation workspace created:"
echo "    ${WORKSPACE}"

# ------------------------------------------------------------
# CREATE A SIMPLE TEST SIMULATION
# ------------------------------------------------------------

print_header "CREATING NS-3 TEST SIMULATION"

TEST_FILE="${NS3_DIR}/scratch/install-test.cc"

cat > "${TEST_FILE}" <<'EOF'
#include "ns3/core-module.h"
#include "ns3/network-module.h"
#include "ns3/internet-module.h"
#include "ns3/point-to-point-module.h"
#include "ns3/applications-module.h"
#include "ns3/netanim-module.h"

using namespace ns3;

int main()
{
    NodeContainer nodes;
    nodes.Create(3);

    PointToPointHelper p2p;
    p2p.SetDeviceAttribute("DataRate", StringValue("10Mbps"));
    p2p.SetChannelAttribute("Delay", StringValue("2ms"));

    NetDeviceContainer devices01;
    devices01 = p2p.Install(nodes.Get(0), nodes.Get(1));

    NetDeviceContainer devices12;
    devices12 = p2p.Install(nodes.Get(1), nodes.Get(2));

    InternetStackHelper internet;
    internet.Install(nodes);

    Ipv4AddressHelper address;

    address.SetBase(
        "10.1.1.0",
        "255.255.255.0"
    );

    Ipv4InterfaceContainer interfaces01;
    interfaces01 = address.Assign(devices01);

    address.SetBase(
        "10.1.2.0",
        "255.255.255.0"
    );

    Ipv4InterfaceContainer interfaces12;
    interfaces12 = address.Assign(devices12);

    UdpEchoServerHelper echoServer(9);

    ApplicationContainer serverApps =
        echoServer.Install(nodes.Get(2));

    serverApps.Start(Seconds(1.0));
    serverApps.Stop(Seconds(10.0));

    UdpEchoClientHelper echoClient(
        interfaces12.GetAddress(1),
        9
    );

    echoClient.SetAttribute(
        "MaxPackets",
        UintegerValue(10)
    );

    echoClient.SetAttribute(
        "Interval",
        TimeValue(Seconds(0.5))
    );

    echoClient.SetAttribute(
        "PacketSize",
        UintegerValue(1024)
    );

    ApplicationContainer clientApps =
        echoClient.Install(nodes.Get(0));

    clientApps.Start(Seconds(2.0));
    clientApps.Stop(Seconds(9.0));

    AnimationInterface animation(
        "${INSTALL_DIR}/simulations/xml/install-test.xml"
    );

    animation.SetConstantPosition(nodes.Get(0), 0.0, 20.0);
    animation.SetConstantPosition(nodes.Get(1), 50.0, 20.0);
    animation.SetConstantPosition(nodes.Get(2), 100.0, 20.0);

    Simulator::Stop(Seconds(10.0));

    Simulator::Run();
    Simulator::Destroy();

    return 0;
}
EOF

success "Test simulation source created:"
echo "    ${TEST_FILE}"

# ------------------------------------------------------------
# BUILD TEST SIMULATION
# ------------------------------------------------------------

print_header "BUILDING TEST SIMULATION"

cd "${NS3_DIR}"

ns3 build

success "Test simulation built."

# ------------------------------------------------------------
# RUN TEST SIMULATION
# ------------------------------------------------------------

print_header "RUNNING TEST SIMULATION"

ns3 run install-test

success "Test simulation completed."

# ------------------------------------------------------------
# VERIFY XML
# ------------------------------------------------------------

print_header "VERIFYING NETANIM XML OUTPUT"

XML_FILE="${WORKSPACE}/xml/install-test.xml"

if [[ -f "${XML_FILE}" ]]; then

    ls -lh "${XML_FILE}"

    success "NetAnim XML was successfully generated."

else

    error "Expected XML file was not generated:"
    echo "    ${XML_FILE}"

    exit 1

fi

# ------------------------------------------------------------
# FINAL VERIFICATION
# ------------------------------------------------------------

print_header "FINAL INSTALLATION VERIFICATION"

echo "Installation directory:"
echo "    ${INSTALL_DIR}"

echo

echo "NS-3:"
echo "    ${NS3_DIR}"

echo

echo "NetAnim:"
echo "    ${NETANIM_BINARY}"

echo

echo "Simulation workspace:"
echo "    ${WORKSPACE}"

echo

echo "Global commands:"
echo "    $(command -v ns3)"
echo "    $(command -v netanim)"

echo

echo "Generated test animation:"
echo "    ${XML_FILE}"

echo

echo -e "${GREEN}============================================================${NC}"
echo -e "${GREEN} INSTALLATION COMPLETED SUCCESSFULLY${NC}"
echo -e "${GREEN}============================================================${NC}"

echo
echo "You can now use:"
echo
echo "    ns3"
echo
echo "    netanim"
echo
echo "For example:"
echo
echo "    cd ${NS3_DIR}"
echo "    ns3 run install-test"
echo
echo "Then open the generated animation with:"
echo
echo "    netanim ${XML_FILE}"
echo
echo "Or simply:"
echo
echo "    netanim"
echo
echo "and open:"
echo
echo "    ${XML_FILE}"
echo
echo "============================================================"
