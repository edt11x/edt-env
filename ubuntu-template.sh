#!/bin/bash

# If the script stops early, report the failing command, exit code, and why.

describe_failure() {
    local cmd=$1
    local code=$2
    case $cmd in
        *'apt '*|*'apt-get '*|*'dpkg '*)
            echo "A package-manager command failed. Check package names, apt repositories, and network access."
            ;;
        *wget*|*curl*)
            echo "A download failed. Check network connectivity and the remote URL."
            ;;
        *snap*)
            echo "A snap command failed. Check that snapd is running and the snap name is valid."
            ;;
        *npm*)
            echo "An npm command failed."
            ;;
        *'pip '*|*'pip3 '*)
            echo "A pip command failed. Python packages may be OS-managed."
            ;;
        *docker*)
            echo "A Docker command failed. Check that Docker is installed and the daemon is running."
            ;;
        *systemctl*)
            echo "A systemd command failed."
            ;;
        exit\ *)
            echo "The script called exit ${code} before finishing normally."
            ;;
        *)
            echo "The command exited with status ${code}, so the script stopped (errexit / set -e)."
            ;;
    esac
}

report_early_exit() {
    local exit_code=$1
    local failed_cmd=$2
    local line_no=$3

    trap - ERR EXIT
    set +x

    local description
    description=$(describe_failure "$failed_cmd" "$exit_code")

    {
        echo
        echo "=================================================="
        echo "ERROR: ubuntu-template.sh ended early"
        echo "=================================================="
        echo "Failing command : ${failed_cmd}"
        echo "Exit code       : ${exit_code}"
        echo "Line            : ${line_no}"
        echo "Description     : ${description}"
        echo "=================================================="
    } >&2
}

on_error() {
    local exit_code=$1
    local line_no=$2
    local failed_cmd=$3

    # Honour set +e so expected failures do not abort the script.
    case $- in
        *e*) ;;
        *) return 0 ;;
    esac

    report_early_exit "$exit_code" "$failed_cmd" "$line_no"
    exit "$exit_code"
}

on_exit() {
    local exit_code=$1
    local failed_cmd=$2

    if [ "$exit_code" -eq 0 ]; then
        return 0
    fi
    report_early_exit "$exit_code" "$failed_cmd" "n/a"
}

trap 'on_error $? $LINENO "$BASH_COMMAND"' ERR
trap 'on_exit $? "$BASH_COMMAND"' EXIT

echo Try to get a good update before we start
sudo apt update
sudo apt upgrade -y --allow-downgrades
sudo apt autoremove -y
echo Try to get rid of the packages we do not want
if [[ $(apt-cache search --names-only '^oss4-dev-.*') ]]
then
    try sudo apt-get remove -y oss4-dev
fi
# Remove node, we want to use Node Version Manager, nvm
sudo apt remove -y nodejs
sudo apt remove -y node-grunt-cli
sudo apt purge -y nodejs
sudo apt purge -y node-grunt-cli
echo A good chance of failures for these couple of packages
echo "Things that might fail..."
set -e
sudo apt --fix-broken install -y
sudo apt install -y qemu-system
echo "Done with things that might fail."
echo Try all the packages we think will succeed

# Get the Ubuntu version (also used later for Docker)
VERSION=$(lsb_release -rs)

# These packages are not available on Ubuntu 26.04 or higher
if dpkg --compare-versions "$VERSION" lt 26.04; then
    echo "Ubuntu $VERSION is older than 26.04; installing packages not available on 26.04+"
    sudo apt -y --ignore-missing install \
    2to3 \
    g++-9-aarch64-linux-gnu \
    gcc-9-aarch64-linux-gnu \
    liblz4-tool \
    libu2f-udev \
    ntpdate \
    qemu-user-static
else
    echo "Ubuntu $VERSION is 26.04 or higher; skipping packages that are not available"
fi

# rpi-imager is not available on Ubuntu 20.04 or older
if dpkg --compare-versions "$VERSION" gt 20.04; then
    echo "Ubuntu $VERSION is newer than 20.04; installing rpi-imager"
    sudo apt -y --ignore-missing install \
    rpi-imager
else
    echo "Ubuntu $VERSION is 20.04 or older; skipping rpi-imager (not available)"
fi

sudo apt -y --ignore-missing install \
apache2 \
apt-file \
astyle \
autoconf \
autopoint \
bash \
bc \
binfmt-support \
binutils-aarch64-linux-gnu \
bison \
build-essential \
ccache \
cargo \
chrpath \
clang \
cmake \
cpio \
cppcheck \
crossbuild-essential-arm64 \
curl \
dbus-x11 \
debianutils \
diffstat \
dnsmasq \
dnsutils \
doxygen \
dstat \
ethtool \
file \
g++-aarch64-linux-gnu \
gawk \
gcc-aarch64-linux-gnu \
gdb-multiarch \
gdb \
gir1.2-gtop-2.0 lm-sensors \
git \
git-core \
glances \
gnome-session \
gnome-tweaks \
graphviz \
gzip \
htop \
inetutils-tools \
inetutils-traceroute \
iperf3 \
iproute2 \
iputils-ping \
iwyu \
jq \
keepassxc \
kpartx \
lld \
libc-ares-dev \
libc6-dev \
libcurl4-openssl-dev \
libelf-dev \
libenv-path-perl \
libev-dev \
libevent-dev \
libffi-dev \
libfile-dircompare-perl \
libncurses5-dev \
libperl-dev \
libsdl1.2-dev \
libsnmp-dev \
libssl-dev \
libsqlite3-dev \
libtool \
locales \
locate \
lshw \
lzop \
lz4 \
make \
meld \
minicom \
mtd-utils \
mosh \
mtr \
net-tools \
openvpn \
p7zip-full \
par2 \
php \
php-json \
php-mbstring \
php-xml \
pip \
procps \
python3 \
python3-dev \
python3-git \
python3-gpg \
python3-jinja2 \
python3-pexpect \
python3-pip \
python3-subunit \
python3-tk \
python3-venv \
python3-virtualenv \
qemu-system-arm \
quilt \
remmina remmina-plugin-rdp remmina-plugin-vnc \
ripgrep \
rsync \
ruby \
rust-all \
scons \
screen \
secure-delete \
snmp \
snmpd \
sqlite3 \
ssh \
socat \
software-properties-common \
sudo \
sysstat \
tcpdump \
texinfo \
tigervnc-standalone-server tigervnc-xorg-extension tigervnc-viewer \
tmux \
tmux-plugin-manager \
ubuntu-desktop \
ubuntu-gnome-desktop \
unzip \
vim \
vim-gtk3 \
wget \
whois \
xclip \
xfce4 xfce4-session \
xfce4-goodies \
xrdp xorgxrdp \
xsltproc \
xterm \
xz-utils \
zlib1g \
zlib1g-dev \
zstd \
iftop \
nload \
bmon \
hping3 \
ifstat \
device-tree-compiler \
flex \
sshpass \
xsel \
parcellite \
uhubctl \
xfce4 \
xfce4-goodies \
shellcheck \
python3-bashate \
devscripts \
flatpak \
ffmpeg \
rpm \
rpmlint \

if [ $? = 0 ]
then
    echo "Individual package install succeeded."
else
    echo "Something is WRONG with the individual package install !!!"
fi

if systemd-detect-virt
then
    echo "Installing open-vm-tools for the Virtual Machine"
    sudo apt install open-vm-tools
else
    echo "Not a Virtual Machine, not installing open-vm-tools"
fi

# Primary detection using systemd (most reliable on Ubuntu)
VIRT=$(systemd-detect-virt 2>/dev/null || echo "none")

# Fallback/additional checks for robustness
IS_QEMU=false

if [[ "$VIRT" == "qemu" || "$VIRT" == "kvm" ]]; then
    IS_QEMU=true
else
    # Extra checks in case detection is masked
    if grep -qi qemu /proc/cpuinfo 2>/dev/null; then
        IS_QEMU=true
    elif sudo dmidecode -s system-manufacturer 2>/dev/null | grep -qi qemu; then
        IS_QEMU=true
    elif sudo dmidecode -s system-product-name 2>/dev/null | grep -qiE 'qemu|standard pc'; then
        IS_QEMU=true
    fi
fi

if $IS_QEMU
then
    echo "Installing qemu-guest-agent"
    sudo apt install -y qemu-guest-agent
else
    echo "We are not running under QEMU"
fi

set -x
sudo apt update --fix-missing -y
sudo apt --fix-broken install -y
sudo apt autoremove -y
sudo apt-mark showhold
sudo apt-get check
sudo dpkg --audit
set +e
sudo dpkg -l | grep -E '^..r'
if [ $? = 0 ]
then
    echo "Found packages that need reconfigured"
    exit 1
else
    echo "No packages need to be reconfigured"
fi
set -e
set +x
echo " "
echo " "
echo "=================================================="
echo "Packages that may have multiple names in different versions"
echo "=================================================="
sudo apt install -y gnome-shell-extension-manager || sudo apt install -y gnome-shell-extensions
echo " "
echo " "
echo "=================================================="
echo "Other package managers"
echo "=================================================="
echo "Trying npm"
echo "=================================================="
sudo npm install -g npm || true
sudo npm install -g snyk || true
sudo npm install -g canvas || true
echo "=================================================="
echo "Trying pip"
echo "=================================================="
set +x
echo "pip for wic and kas may fail due to Python being controlled by the OS"
set +e
sudo apt install -y wic || pip install wic
sudo apt install -y kas || pip install kas

snap list | grep hello-world
if [ $? != 0 ]
then
    sudo snap install hello-world
fi
snap list | grep dust
if [ $? != 0 ]
then
    sudo snap install dust
fi
snap list | grep -w go
if [ $? != 0 ]
then
    sudo snap install go --classic
fi
sudo snap refresh || true
set +e
echo " "
echo " "
echo "=================================================="
echo "Try to install Google Chrome"
echo "=================================================="
# Official Google Linux package signing key:
# https://www.google.com/linuxrepositories/
# https://dl.google.com/linux/linux_signing_key.pub
sudo install -m 0755 -d /usr/share/keyrings
# Google's documented apt trust path (replaces deprecated apt-key)
wget -q -O - https://dl.google.com/linux/linux_signing_key.pub | sudo tee /etc/apt/trusted.gpg.d/google.asc >/dev/null
# Scoped keyring matching Chrome's signed-by path
wget -q -O - https://dl.google.com/linux/linux_signing_key.pub | gpg --dearmor | sudo tee /usr/share/keyrings/google-chrome.gpg >/dev/null
echo "deb [arch=amd64 signed-by=/usr/share/keyrings/google-chrome.gpg] https://dl.google.com/linux/chrome/deb/ stable main" | sudo tee /etc/apt/sources.list.d/google-chrome.list > /dev/null
sudo apt update
sudo apt install -y google-chrome-stable
echo " "
echo " "
echo "=================================================="
echo "Try to install Docker from the Docker site"
echo "=================================================="

# Compare the Ubuntu version detected earlier
if (( $(echo "$VERSION >= 22.04" | bc -l) )); then
    echo "Ubuntu version is at least 22.04"
    # Remove any Docker packages installed from Ubuntu repositories (not Docker's official repo)
    UBUNTU_DOCKER_PKGS="docker.io docker-compose docker-compose-v2 docker-doc podman-docker containerd runc"
    PKGS_TO_REMOVE=""
    for pkg in $UBUNTU_DOCKER_PKGS; do
        if dpkg -l "$pkg" 2>/dev/null | grep -q '^ii'; then
            PKGS_TO_REMOVE="$PKGS_TO_REMOVE $pkg"
        fi
    done
    if [ -n "$PKGS_TO_REMOVE" ]; then
        echo "Removing Ubuntu-repository Docker packages:$PKGS_TO_REMOVE"
        # shellcheck disable=SC2086
        sudo apt remove -y $PKGS_TO_REMOVE
    else
        echo "No Ubuntu-repository Docker packages found to remove."
    fi
    # Add Docker's official GPG key:
    sudo apt update
    sudo apt install -y ca-certificates curl
    sudo install -m 0755 -d /etc/apt/keyrings
    sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
    sudo chmod a+r /etc/apt/keyrings/docker.asc

    # Add the repository to Apt sources:
    if [ ! -e /etc/apt/sources.list.d/docker.sources ]
    then
        sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Signed-By: /etc/apt/keyrings/docker.asc
EOF
    fi

    set -x
    sudo apt update
    sudo systemctl stop docker.service || true
    sudo systemctl stop docker.socket || true
    sudo apt install -y docker.io
    sudo apt install -y docker-compose-plugin
    sudo apt install -y docker-buildx-plugin
    sudo systemctl enable --now docker
    sudo usermod -aG docker $USER
    # newgrp docker
    docker version
    docker compose version
    docker run hello-world
    set +x
else
    echo "Ubuntu version is less than 22.04"
    echo "We will skip the official Docker version"
fi
echo "Done."
exit 0
