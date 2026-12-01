#!/usr/bin/env bash
set -euo pipefail

# Detect NVIDIA GPUs and install the Ubuntu-recommended proprietary driver.
# Prefer ubuntu-drivers (and -open packages when Ubuntu recommends them for
# Turing and newer). Idempotent: if nvidia-smi already works, report and exit.
# Does not run the NVIDIA .run installer. Very old cards may need legacy
# drivers or stay on nouveau — see notes printed when that applies.

NOUVEAU_BLACKLIST='/etc/modprobe.d/blacklist-nouveau.conf'

have_cmd() {
	command -v "$1" >/dev/null 2>&1
}

is_desktop() {
	# Desktop if a known session/desktop meta package or display manager is present.
	if dpkg -l ubuntu-desktop ubuntu-desktop-minimal ubuntu-gnome-desktop 2>/dev/null \
		| grep -q '^ii'; then
		return 0
	fi
	if systemctl list-unit-files 2>/dev/null | grep -qE 'gdm|lightdm|sddm|xdm'; then
		return 0
	fi
	if [[ -n "${DISPLAY:-}" || -n "${WAYLAND_DISPLAY:-}" ]]; then
		return 0
	fi
	return 1
}

is_hybrid() {
	# NVIDIA plus another VGA/3D controller (Intel/AMD iGPU) → hybrid.
	local non_nvidia
	non_nvidia=$(lspci -nn 2>/dev/null | grep -E 'VGA compatible controller|3D controller' \
		| grep -vi '\[10de:' || true)
	[[ -n "$non_nvidia" ]]
}

ensure_pciutils() {
	if have_cmd lspci; then
		return 0
	fi
	echo "pciutils (lspci) is missing; installing..."
	sudo apt-get update
	sudo apt-get install -y pciutils
}

list_nvidia_gpus() {
	# Vendor 10de = NVIDIA. Match VGA and 3D controllers only.
	lspci -nn | grep -E 'VGA compatible controller|3D controller' | grep -i '\[10de:' || true
}

nvidia_smi_ok() {
	have_cmd nvidia-smi && nvidia-smi >/dev/null 2>&1
}

safe_cleanup_runfile_remnants() {
	# Only remove clearly temporary NVIDIA .run extract trees under /tmp.
	# Do not touch installed modules, /usr, or apt-managed packages.
	local d
	shopt -s nullglob
	for d in /tmp/NVIDIA-Linux-*-*; do
		if [[ -d "$d" && ! -e "$d/.installer-running" ]]; then
			echo "Removing leftover .run extract directory: $d"
			sudo rm -rf "$d"
		fi
	done
	shopt -u nullglob

	# If apt already owns the driver and nvidia-uninstall from a .run is present, warn only.
	if have_cmd nvidia-uninstall && dpkg -l 'nvidia-driver-*' 2>/dev/null | grep -q '^ii'; then
		echo "Note: nvidia-uninstall (from an NVIDIA .run installer) is on PATH while"
		echo "      apt nvidia-driver packages are also installed. Prefer the Ubuntu"
		echo "      packages; remove the .run stack only with care if you still need to."
	fi
}

note_legacy_or_nouveau() {
	local models=$1
	# Heuristic notes for very old generations; ubuntu-drivers still decides the package.
	if echo "$models" | grep -qiE 'GeForce [2-6][0-9]{2}[^0-9]|GeForce [789][0-9]{2}[^0-9]|Quadro [FNX]|Tesla C|GTX [2-5][0-9]{2}[^0-9]'; then
		echo
		echo "Note: this GPU looks older. Ubuntu may recommend a legacy nvidia-driver-*"
		echo "      package, or no proprietary driver at all (nouveau only)."
		echo "      If ubuntu-drivers has nothing suitable, staying on nouveau is expected."
	fi
}

check_secure_boot() {
	if ! have_cmd mokutil; then
		sudo apt-get install -y mokutil || true
	fi
	if ! have_cmd mokutil; then
		echo "mokutil is not available; cannot report Secure Boot state."
		return 0
	fi

	local sb
	sb=$(mokutil --sb-state 2>/dev/null || true)
	echo "Secure Boot: ${sb:-unknown}"

	if echo "$sb" | grep -qi 'enabled'; then
		echo
		echo "Secure Boot is enabled. The NVIDIA DKMS modules must be enrolled in MOK"
		echo "the first time they are built, or the driver will not load after reboot."
		echo
		echo "Typical enrollment (after this script finishes and you reboot once):"
		echo "  1. At the blue MOK management screen, choose Enroll MOK."
		echo "  2. Enter the one-time password you set when mokutil/dkms prompted you."
		echo "  3. Confirm and reboot again."
		echo "If no MOK prompt appeared, run: sudo mokutil --import <dkms-mok.der>"
		echo "  (DKMS usually prints the exact path when it generates the key.)"
	fi
}

ensure_nouveau_blacklisted() {
	if [[ -f "$NOUVEAU_BLACKLIST" ]] && grep -q 'blacklist nouveau' "$NOUVEAU_BLACKLIST"; then
		echo "nouveau is already blacklisted in $NOUVEAU_BLACKLIST"
		return 0
	fi
	echo "Blacklisting nouveau so it does not conflict with the NVIDIA driver..."
	sudo tee "$NOUVEAU_BLACKLIST" >/dev/null <<'EOF'
# Written by ubuntu-nvidia.sh — block nouveau while using proprietary NVIDIA drivers.
blacklist nouveau
options nouveau modeset=0
EOF
}

update_initramfs_safe() {
	if have_cmd update-initramfs; then
		echo "Updating initramfs..."
		sudo update-initramfs -u
	else
		echo "update-initramfs not found; skip initramfs refresh."
	fi
}

install_helper_packages() {
	local pkgs=()
	if is_desktop; then
		pkgs+=(nvidia-settings)
		if is_hybrid; then
			pkgs+=(nvidia-prime)
		fi
	else
		echo "Server/headless profile: skipping nvidia-settings GUI."
		if is_hybrid; then
			pkgs+=(nvidia-prime)
		fi
	fi
	if ((${#pkgs[@]} > 0)); then
		echo "Installing helper packages: ${pkgs[*]}"
		sudo apt-get install -y "${pkgs[@]}"
	fi
}

# --- main ---

echo "=================================================="
echo "ubuntu-nvidia.sh — NVIDIA GPU detection and drivers"
echo "=================================================="

ensure_pciutils

NVIDIA_LINES=$(list_nvidia_gpus)
if [[ -z "$NVIDIA_LINES" ]]; then
	echo "No NVIDIA VGA/3D GPU found (PCI vendor 10de)."
	echo "Nothing to install. Exiting without changes."
	exit 0
fi

echo "NVIDIA GPU(s) detected:"
echo "$NVIDIA_LINES"
note_legacy_or_nouveau "$NVIDIA_LINES"

if nvidia_smi_ok; then
	echo
	echo "nvidia-smi already works; driver stack looks ready."
	nvidia-smi
	safe_cleanup_runfile_remnants
	check_secure_boot
	echo
	echo "Reboot is still recommended after any earlier driver change so the"
	echo "kernel module and display stack match what is installed."
	echo "Done."
	exit 0
fi

echo
echo "nvidia-smi is missing or not working yet; continuing with Ubuntu drivers..."

sudo apt-get update
sudo apt-get install -y ubuntu-drivers-common

echo
echo "Available drivers (ubuntu-drivers devices):"
ubuntu-drivers devices || true

# Prefer the Ubuntu recommended path. ubuntu-drivers install picks the
# recommended package, including nvidia-driver-XXX-open for Turing+ when
# that is what Ubuntu marks as recommended.
echo
echo "Installing the Ubuntu-recommended NVIDIA driver..."
if sudo ubuntu-drivers install; then
	echo "ubuntu-drivers install completed."
else
	echo "ubuntu-drivers install reported a failure; trying to pick a recommended package name..."
	RECOMMENDED=$(ubuntu-drivers devices 2>/dev/null | awk '/recommended/ {print $3; exit}' || true)
	if [[ -z "$RECOMMENDED" ]]; then
		RECOMMENDED=$(ubuntu-drivers list 2>/dev/null | awk '/recommended/ {print $1; exit}' || true)
	fi
	if [[ -n "$RECOMMENDED" ]]; then
		echo "Installing recommended package: $RECOMMENDED"
		sudo apt-get install -y "$RECOMMENDED"
	else
		echo "No recommended nvidia-driver package was found."
		echo "For very old cards, proprietary drivers may be unavailable; nouveau may be the only option."
		exit 0
	fi
fi

ensure_nouveau_blacklisted
update_initramfs_safe
install_helper_packages
safe_cleanup_runfile_remnants
check_secure_boot

echo
if nvidia_smi_ok; then
	echo "nvidia-smi works in this session:"
	nvidia-smi
else
	echo "nvidia-smi is not usable until after a reboot (expected on a fresh install)."
fi

echo
echo "=================================================="
echo "Reboot required to load the NVIDIA kernel module and finish MOK"
echo "enrollment if Secure Boot prompted for it."
echo "After reboot, verify with: nvidia-smi"
echo "=================================================="
echo "Done."
exit 0
