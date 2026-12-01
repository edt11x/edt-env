#!/bin/bash
set -e
set -x

# Official Google Linux package signing key:
# https://www.google.com/linuxrepositories/
# https://dl.google.com/linux/linux_signing_key.pub
# rpm silently fails when importing new subkeys onto an existing key.
rpm -q gpg-pubkey --qf '%{NAME}-%{VERSION}-%{RELEASE}  %{SUMMARY}\n' | grep -i google || true
sudo rpm -e gpg-pubkey-7fac5991-* gpg-pubkey-d38b4796-* 2>/dev/null || true
curl -fsSL -O https://dl.google.com/linux/linux_signing_key.pub
sudo rpm --import linux_signing_key.pub
rm -f linux_signing_key.pub

sudo dnf install -y fedora-workstation-repositories
sudo dnf config-manager setopt google-chrome.enabled=1
sudo dnf clean all
sudo dnf install google-chrome-stable -y
