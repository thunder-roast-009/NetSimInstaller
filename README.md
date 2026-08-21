Absolutely. Here is a complete README.md matching the install-network-simulation.sh script above.

# NS-3 + NetAnim Network Simulation Environment

Complete end-to-end installation and verification setup for **NS-3.48** and **NetAnim** on Ubuntu.

This setup is designed for network simulation, traffic analysis, congestion experiments, packet-loss experiments, mobility simulations, routing experiments, and visualization through NetAnim.

---

## 1. What This Installs

The installation script installs and configures:

### NS-3

- NS-3.48
- C/C++ build tools
- CMake
- Ninja
- Python 3
- Git
- Mercurial
- NS-3 examples
- NS-3 test suite

### NetAnim

- NetAnim
- Qt5 development libraries
- Qt5 build tools
- CMake build environment

### Network Analysis Tools

- tcpdump
- Wireshark
- SQLite
- libsqlite3-dev
- libxml2
- libxml2-dev

### Additional NS-3 Dependencies

- Eigen3
- GNU Scientific Library
- Boost
- OpenMPI

---

# 2. Installation Directory

Everything is installed under:

```text
~/network-simulation/


The resulting structure is approximately:

~/network-simulation/
├── ns-3.48/
│   ├── scratch/
│   ├── examples/
│   ├── src/
│   ├── build/
│   └── ...
│
├── netanim/
│   ├── build/
│   │   └── netanim
│   └── ...
│
└── simulations/
    ├── xml/
    ├── pcap/
    ├── results/
    └── logs/

3. Requirements

Recommended operating system:

Ubuntu 24.04 LTS


The computer should have:

Internet access
sudo privileges
At least several GB of free disk space
A working C++ compiler

The installation script automatically installs the required development packages.

4. Installation

Place the installation script in a directory of your choice:

install-network-simulation.sh


Make it executable:

chmod +x install-network-simulation.sh


Run it:

./install-network-simulation.sh


The script will ask before removing an existing NS-3.48 or NetAnim source directory.

5. What the Script Does

The installer performs the following operations.

Step 1 — Update Ubuntu
sudo apt update

Step 2 — Remove Old NS-2/NAM

The script only attempts to remove:

ns2
nam


It does not automatically remove your NS-3 installation.

It also performs:

sudo apt autoremove -y

6. Build Dependencies

The script installs:

build-essential
g++
gcc
make
cmake
ninja-build
pkg-config
git
mercurial
wget
curl
unzip
tar
bzip2
python3
python3-dev
python3-pip
python3-setuptools
python3-venv


These provide the compiler, build system, source-control tools, and Python environment required by NS-3.

7. Qt5 / NetAnim Dependencies

The following Qt5 packages are installed:

sudo apt install -y \
    qtbase5-dev \
    qtchooser \
    qt5-qmake \
    qtbase5-dev-tools


These are used to build NetAnim.

You can verify Qt after installation:

qmake --version


Expected output will look similar to:

QMake version 3.1
Using Qt version 5.15.x

8. Network Analysis Tools

The installer also installs:

tcpdump
wireshark
sqlite3
libsqlite3-dev
libxml2
libxml2-dev


These are useful when analyzing simulation traffic and packet captures.

For example:

tcpdump --version


and:

sqlite3 --version

9. MPI Support

OpenMPI packages are installed:

openmpi-bin
openmpi-common
openmpi-doc
libopenmpi-dev


MPI is optional for normal NS-3 simulations but can be useful for distributed simulation scenarios.

Verify:

mpirun --version

10. NS-3 Installation

The script installs:

NS-3.48


into:

~/network-simulation/ns-3.48


After entering the directory:

cd ~/network-simulation/ns-3.48


you can configure NS-3 with:

./ns3 configure --enable-examples --enable-tests


The installation script performs this automatically.

11. Building NS-3

The script builds NS-3 using all available CPU threads:

./ns3 build -j "$(nproc)"


You can manually rebuild later with:

cd ~/network-simulation/ns-3.48
ns3 build


or:

./ns3 build

12. Running the NS-3 Test Suite

The installer runs:

./test.py


This verifies that the NS-3 build is functioning correctly.

You can run the tests again later:

cd ~/network-simulation/ns-3.48
./test.py

13. Global NS-3 Command

The installer creates:

/usr/local/bin/ns3


which points to:

~/network-simulation/ns-3.48/ns3


This means you can run NS-3 from any directory.

For example:

cd ~
ns3 --version


or:

cd ~/Desktop
ns3 --version


or:

cd ~/network-simulation
ns3 --version


You do not need to type the full NS-3 path.

Verify:

command -v ns3


Expected:

/usr/local/bin/ns3

14. NetAnim Installation

NetAnim is downloaded into:

~/network-simulation/netanim


It is then built using CMake.

The build process is approximately:

cd ~/network-simulation/netanim

rm -rf build
mkdir build
cd build

cmake ..
cmake --build . --parallel "$(nproc)"


The installer automatically searches for the generated NetAnim executable.

Depending on the NetAnim build configuration, it may be located at:

~/network-simulation/netanim/build/netanim


or:

~/network-simulation/netanim/build/bin/netanim


The script handles both cases.

15. Global NetAnim Command

The installer creates:

/usr/local/bin/netanim


which points to the actual NetAnim executable.

Therefore you can launch NetAnim from anywhere:

netanim


Verify:

command -v netanim


Expected:

/usr/local/bin/netanim

16. Running NetAnim

Launch NetAnim:

netanim


Then open an NS-3 animation XML file.

For example:

~/network-simulation/simulations/xml/install-test.xml


You can also pass the XML file directly:

netanim ~/network-simulation/simulations/xml/install-test.xml

17. End-to-End Installation Test

The installer creates a small NS-3 simulation:

scratch/install-test.cc


The simulation contains:

Node 0 -------- Node 1 -------- Node 2


It uses point-to-point links and UDP traffic.

The simulation also creates a NetAnim XML file.

The generated file is:

~/network-simulation/simulations/xml/install-test.xml

18. Run the Test Simulation Manually

Go to NS-3:

cd ~/network-simulation/ns-3.48


Build:

ns3 build


Run:

ns3 run install-test


After execution, check:

ls -lh ~/network-simulation/simulations/xml/install-test.xml


If the file exists, NS-3 successfully generated the NetAnim animation.

19. View the Test Simulation

Run:

netanim


Open:

~/network-simulation/simulations/xml/install-test.xml


You should see three nodes.

The simulation sends UDP packets from the first node toward the last node.

NetAnim can visualize:

Node positions
Links
Packet transmissions
Packet movement
Simulation time
Application traffic
Network topology
20. Creating Your Own Simulation

NS-3 simulations can be placed in:

~/network-simulation/ns-3.48/scratch/


For example:

scratch/congestion.cc


Then build:

cd ~/network-simulation/ns-3.48
ns3 build


Run:

ns3 run congestion


If the program creates:

congestion.xml


you can open it with:

netanim congestion.xml

21. Recommended Simulation Workflow

For every new simulation:

Create source file
cd ~/network-simulation/ns-3.48

nano scratch/congestion.cc


Save the file.

Build
ns3 build

Run
ns3 run congestion

Check generated files
ls -lh


or:

find . -maxdepth 2 -type f \
    \( -name "*.xml" -o -name "*.pcap" -o -name "*.db" \)

Open NetAnim
netanim

22. Packet Capture

For simulations that use NS-3 packet capture:

p2p.EnablePcapAll("simulation");


NS-3 can generate files such as:

simulation-0-0.pcap
simulation-1-0.pcap


You can inspect them using:

tcpdump -r simulation-0-0.pcap


or open them with Wireshark:

wireshark simulation-0-0.pcap

23. Wireshark

Wireshark is optional but recommended for packet-level analysis.

Start Wireshark:

wireshark


Open a .pcap file generated by NS-3.

You can inspect:

Ethernet
IPv4/IPv6
TCP
UDP
ICMP
Packet sizes
Ports
Protocol fields
Packet timing
24. NetAnim and Mobility

For moving nodes, NS-3 should use a mobility model.

For example:

MobilityHelper mobility;

mobility.SetMobilityModel(
    "ns3::ConstantVelocityMobilityModel"
);

mobility.Install(nodes);


Then configure movement:

Ptr<ConstantVelocityMobilityModel> model =
    nodes.Get(0)->GetObject<ConstantVelocityMobilityModel>();

model->SetVelocity(
    Vector(10.0, 0.0, 0.0)
);


This allows NetAnim to visualize node movement.

25. Static Nodes

If a node does not move, assign a constant position:

AnimationInterface animation("simulation.xml");

animation.SetConstantPosition(
    nodes.Get(0),
    0.0,
    20.0
);


This prevents warnings such as:

AnimationInterface WARNING:
Node does not have a mobility model.

26. Network Congestion Simulation

The environment is intended to support experiments such as:

             Heavy Traffic
                  |
                  v
Node A ------ Router ------ Node B
               /   \
              /     \
          Flow 1    Flow 2
             \       /
              \     /
               Node C


You can investigate:

Network congestion
Packet loss
Queue overflow
Throughput
Delay
Jitter
TCP behavior
UDP behavior
Bottleneck links
Multiple simultaneous flows
Routing
Wireless networks
Node mobility
27. Example Congestion Experiment

A typical congestion experiment can use:

Sender 1 --------\
Sender 2 ---------\
Sender 3 ----------> Bottleneck Router ---- Receiver
Sender 4 ---------/


The sender links may have high bandwidth:

100 Mbps


while the bottleneck link might be:

2 Mbps


This creates a congestion point.

Multiple flows then compete for the bottleneck.

28. Useful NS-3 Commands

Show NS-3 version:

ns3 --version


Configure:

cd ~/network-simulation/ns-3.48
ns3 configure


Configure with examples and tests:

ns3 configure --enable-examples --enable-tests


Build:

ns3 build


Build using multiple CPU threads:

ns3 build -j "$(nproc)"


Run a simulation:

ns3 run simulation-name


Run with command-line arguments:

ns3 run "simulation-name --packets=1000 --rate=10Mbps"


Run tests:

./test.py


Clean build artifacts if necessary:

rm -rf build
rm -rf cmake-cache


Then configure and rebuild:

ns3 configure --enable-examples --enable-tests
ns3 build

29. Useful NetAnim Commands

Launch NetAnim:

netanim


Open an XML file:

netanim simulation.xml


Check NetAnim location:

command -v netanim


Find the actual binary:

find ~/network-simulation/netanim \
    -type f \
    -name "netanim" \
    -perm -111

30. Useful Verification Commands

Check NS-3:

command -v ns3
ns3 --version


Check NetAnim:

command -v netanim


Check compiler:

g++ --version


Check CMake:

cmake --version


Check Ninja:

ninja --version


Check Qt:

qmake --version


Check Python:

python3 --version


Check Git:

git --version


Check tcpdump:

tcpdump --version


Check SQLite:

sqlite3 --version


Check MPI:

mpirun --version

31. Troubleshooting
NS-3 command not found

Check:

command -v ns3


If nothing is returned, check:

ls -lh ~/network-simulation/ns-3.48/ns3


Recreate the global command:

sudo ln -sf \
    ~/network-simulation/ns-3.48/ns3 \
    /usr/local/bin/ns3


Then:

ns3 --version

NetAnim command not found

Check:

command -v netanim


Find the executable:

find ~/network-simulation/netanim \
    -type f \
    -name "netanim" \
    -perm -111


Then recreate the symbolic link using the actual path.

For example:

sudo ln -sf \
    ~/network-simulation/netanim/build/netanim \
    /usr/local/bin/netanim

NetAnim executable is not in build/bin

That is not necessarily an error.

Some builds produce:

build/netanim


instead of:

build/bin/netanim


Check:

find ~/network-simulation/netanim/build \
    -type f \
    -name "netanim" \
    -perm -111

NS-3 compilation warnings

Warnings such as:

ISO C++ forbids variable length array


usually indicate an issue in the simulation source code rather than a failure of the NS-3 build.

Prefer:

std::vector<NetDeviceContainer>


instead of:

NetDeviceContainer devices[numberOfFlows];


when the array size is determined at runtime.

NetAnim mobility warning

If you see:

AnimationInterface WARNING:
Node does not have a mobility model.


either install a mobility model or explicitly assign a constant position.

For stationary nodes:

animation.SetConstantPosition(node, x, y);


For moving nodes, use an appropriate NS-3 mobility model.

XML file does not exist

After running:

ns3 run simulation-name


search for generated XML files:

find ~/network-simulation \
    -type f \
    -name "*.xml"


This helps determine where the simulation actually wrote the animation file.

NetAnim Qt warnings

Messages such as:

QSocketNotifier:
Can only be used with threads started with QThread


or:

qt.qpa.wayland:
Wayland does not support QWindow::requestActivate()


may appear when running NetAnim under Ubuntu's Wayland desktop environment.

If NetAnim opens and works normally, these messages are generally not a simulation failure.

32. Important Difference Between NS-3 and NetAnim

NS-3 is the actual network simulator.

NS-3
 |
 +-- Creates nodes
 +-- Creates links
 +-- Creates applications
 +-- Sends packets
 +-- Calculates routing
 +-- Models queues
 +-- Models delay
 +-- Models packet loss
 +-- Collects statistics


NetAnim is the visualization tool.

NS-3 simulation
       |
       v
AnimationInterface
       |
       v
simulation.xml
       |
       v
    NetAnim
       |
       v
Visual representation


NetAnim does not perform the network simulation itself.

33. Recommended Project Organization

For larger projects, keep simulations organized:

~/network-simulation/
│
├── ns-3.48/
│   └── scratch/
│       ├── congestion.cc
│       ├── mobility.cc
│       ├── wireless.cc
│       └── routing.cc
│
├── netanim/
│
└── simulations/
    │
    ├── xml/
    │   ├── congestion.xml
    │   ├── mobility.xml
    │   └── wireless.xml
    │
    ├── pcap/
    │   ├── congestion-0.pcap
    │   └── congestion-1.pcap
    │
    ├── results/
    │
    └── logs/

34. Recommended Workflow for Network Congestion Research

For a congestion experiment:

1. Create topology
Multiple Senders
       |
       v
   Bottleneck
     Router
       |
       v
    Receiver

2. Configure bandwidth

Example:

Sender links:
100 Mbps

Bottleneck:
2 Mbps

3. Generate heavy traffic

Use multiple:

UDP flows


or:

TCP flows

4. Configure queues

Measure:

Queue size
Queue drops

5. Generate NetAnim XML

Use:

AnimationInterface animation("congestion.xml");

6. Generate PCAP

Use:

p2p.EnablePcapAll("congestion");

7. Run simulation
ns3 run congestion

8. Visualize
netanim congestion.xml

9. Analyze packets
wireshark congestion-*.pcap

10. Compare metrics

Measure:

Throughput
Packet loss
Delay
Jitter
Queue occupancy
Packets transmitted
Packets received
Packets dropped

35. Complete Installation Command

Once the script exists, installation is simply:

chmod +x install-network-simulation.sh
./install-network-simulation.sh


After successful installation:

ns3 --version

netanim


and:

cd ~/network-simulation/ns-3.48
ns3 run install-test


Then:

netanim ~/network-simulation/simulations/xml/install-test.xml

36. Final Verification Checklist

The installation is considered successful when all of these work:

command -v ns3

ns3 --version

command -v netanim

qmake --version

cmake --version

g++ --version

python3 --version

tcpdump --version

sqlite3 --version

mpirun --version


Then:

cd ~/network-simulation/ns-3.48
ns3 run install-test


And finally:

ls -lh ~/network-simulation/simulations/xml/install-test.xml


If the XML file exists, the complete pipeline is working:

Ubuntu
  |
  +-- Compiler
  |
  +-- CMake/Ninja
  |
  +-- NS-3.48
  |
  +-- Simulation
  |
  +-- AnimationInterface
  |
  +-- XML
  |
  +-- NetAnim
  |
  +-- Visualization

37. Next Step

Once this installation is working, the next useful simulation is a network congestion + packet-loss experiment.

A realistic topology can be:

                 UDP Flow 1
               /
Sender 1 -----/
              \
               \
Sender 2 -------+------ [ BOTTLENECK ROUTER ] ------ Receiver
               /             2 Mbps
              /
Sender 3 -----/
               \
                \
                 UDP Flow 4


We can then make the simulation generate:

4–10 simultaneous traffic flows
a deliberately constrained bottleneck
queue buildup
packet drops
packet retransmissions
throughput statistics
packet-loss percentage
delay
jitter
PCAP files
NetAnim animation
moving nodes where appropriate

This provides a much more meaningful experiment than simply displaying three static nodes.
