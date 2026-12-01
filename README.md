# edt-env

Scripts Edward Thompson uses to set up a machine. There is no separate style guide in this repo. The conventions below are the ones the scripts already follow.

A template (`ubuntu-template.sh`, `debian-template.sh`, and the other `*-template.sh` files) is the long package install for that system. A script named `<distro>-<product>.sh` installs one vendor tool. `setup-my-environment` is separate: it sets up the home directory, and it is not tied to one distro.

## Conventions

- Scripts live in the root of the repo. Run one by name. They call `sudo` when the package manager needs root.
- Newer scripts start with `#!/usr/bin/env bash` and `set -euo pipefail`. Older ones use `#!/bin/bash`, and some turn on `set -x`.
- A vendor apt or dnf repo is written under `/etc`, then the package is installed. Several scripts end with `Done.` and `exit 0`.
- Running a script again is normal. Repo files get overwritten, and `apt` or `dnf install` is repeated.
- They are not all idempotent. `setup-my-environment` appends to `~/.bashrc` only when a line is missing. Some templates remove packages. `ubuntu-ollama.sh` downloads a model and starts it.
- Do not put secrets, tokens, or passwords in this repo. `update_certs.sh` only refreshes public package-signing keys that are already checked in.
- This repo does not ship a linter config. `ubuntu-template.sh` installs the `shellcheck` package.

`setup-my-environment` looks for this clone at `$HOME/files/home/edt-env`. On Edward's machine that is `/home/user/files/home/edt-env`.

## Layout

Install scripts and `setup-my-environment` are in the repo root.

Public signing keys and one apt source snippet sit beside them:

- `microsoft.asc`
- `linux_signing_key.pub`
- `RPM-GPG-KEY-scootersoftware`
- `rpm-public-key.asc`
- `librewolf.gpg` and `librewolf.sources` (LibreWolf apt source for bullseye, amd64)
- `Ungoogled_Chromium_Release.key`

## Grok, Grok Bot, and Grok Build

On 30 Nov 2026 the coding app was renamed Grok Build. Grok (the chat assistant), Grok Bot, and Grok Build are different products. See the rename announcement: <https://grok.com/news/cursor-is-now-grok-build>.

Grok, the chat assistant, has no official Ubuntu package. The download page offers it on the web, iOS, and Android. There is no `ubuntu-grok.sh`. Do not point that name at another product.

`ubuntu-grok-bot.sh` installs Grok Bot, which does have an official Linux `.deb`. `fedora-grok-bot.sh` already installs that same app from its dnf repo.

`ubuntu-grok-build.sh` installs the Grok Build desktop app. `ubuntu-grok-build-agent.sh` installs the Grok Build CLI. Debian and Fedora have matching scripts. The old `*-cursor.sh` and `*-cursor-agent.sh` names were removed. See [Removed names](#removed-names).

## How to use them on Ubuntu

From the clone:

```bash
cd "$HOME/files/home/edt-env"
./ubuntu-template.sh
./ubuntu-grok-build.sh
./ubuntu-grok-build-agent.sh
./ubuntu-grok-bot.sh
```

The other `ubuntu-*.sh` scripts are the same kind of one-off install. Read a script before you run it. Nothing here signs you in.

### Prerequisites

- Ubuntu with `sudo`, and a network path to the vendor hosts the script curls.
- Apt scripts need `curl`, `ca-certificates`, and `gpg`.
- Grok Build desktop (`ubuntu-grok-build.sh`): the published apt repo is `amd64` and `arm64`. It installs the package still named `cursor`.
- Grok Build CLI (`ubuntu-grok-build-agent.sh`): Linux x86_64 or aarch64, bash, and curl. The installer links `grok` and `agent` under `~/.local/bin`. Open a new shell if `grok` is not on `PATH`. A version that starts with `2.` is the unified CLI.
- Grok Bot (`ubuntu-grok-bot.sh`): `amd64` or `arm64`, `curl`, and `apt`. It reads the current `.deb` from the release feed and installs that file.

## Scripts

### Home directory

- `setup-my-environment` — Java on `PATH` when the OpenJDK 8 dirs exist, `~/.local/bin` on `PATH` for this session, ssh key, vim, bash aliases, docker group, tmux, and clones of the other `edt11x` repos under `$HOME/files/home`.

### Templates

- `ubuntu-template.sh` — Ubuntu package set, with skips for releases that do not have some packages, plus Chrome, Docker's repo on 22.04 and newer, and a few snaps.
- `debian-template.sh` — Debian package set. `-h` and `-V` print help and version. Some packages are skipped on Debian 20.04 and earlier.
- `debian-template-test.sh` — Runs the Debian 20.04 package-gate checks from `debian-template.sh`.
- `fedora-template.sh` — Fedora package set. Uses the Qubes snap helper when it is a Qubes template.
- `mint-template.sh` — Linux Mint apt template, including the ripgrep PPA.
- `raspberry-pi-template.sh` — Raspberry Pi OS apt template. Enables contrib and non-free-firmware in `sources.list`.
- `jetson-nano-template.sh` — Smaller apt package set for a Jetson Nano.
- `alpine-template.sh` — Alpine: GNOME desktop extras, bash, and bash-completion.
- `gentoo-template.sh` — Gentoo: sync portage and emerge a package set. Re-runs itself with sudo if it is not root.
- `brew-template.sh` — Homebrew update and upgrade, then `glab`, `keepingyouawake`, and `secretive`.

### Ubuntu

- `ubuntu-grok-build.sh` — Grok Build desktop app from the apt repo at `downloads.cursor.com`. The package name is `cursor`. Re-runs clean conflicting apt sources/keyrings so they match the vendor `.deb`.
- `ubuntu-grok-build-agent.sh` — Grok Build CLI from `https://x.ai/cli/unified/install.sh`, then `grok --version` when the binary is there.
- `ubuntu-grok-bot.sh` — Grok Bot desktop `.deb` from the stable release feed, then `apt` installs that file.
- `ubuntu-edge.sh` — Microsoft Edge.
- `ubuntu-vscode.sh` — Visual Studio Code.
- `ubuntu-typora.sh` — Typora.
- `ubuntu-glab.sh` — GitLab CLI `glab`, from the Wakemeops apt repo.
- `ubuntu-flatpak.sh` — Replaces distro Flatpak with the flatpak/development PPA.
- `ubuntu-obsidian-snap.sh` — Obsidian snap, classic confinement.
- `ubuntu-ollama.sh` — Ollama, then pulls and runs `llama3.1:8b`.
- `ubuntu-nvidia.sh` — Detects NVIDIA VGA/3D GPUs (`lspci`, vendor `10de`), installs the Ubuntu-recommended proprietary driver via `ubuntu-drivers`, blacklists nouveau, and notes Secure Boot / MOK enrollment. No GPU → exits without changes.
- `ubuntu-xrdp.sh` — Xfce and xrdp.

### Debian

- `debian-grok-build.sh` — Grok Build desktop app, same apt repo and self-heal as Ubuntu. The package name is `cursor`.
- `debian-grok-build-agent.sh` — Grok Build CLI, same installer as Ubuntu.
- `debian-edge.sh` — Microsoft Edge.
- `debian-vscode.sh` — Visual Studio Code.
- `debian-typora.sh` — Typora.
- `debian-slack.sh` — Slack's `slack-desktop` package. The Debian package named `slack` is a different program.
- `debian-glab.sh` — GitLab CLI `glab`, from the Wakemeops apt repo.
- `debian-rust.sh` — Removes distro Rust and installs rustup.
- `debian-globalprotect.sh` — GlobalProtect-openconnect 2.5.1 from its deb installer, after removing old yuezk apt lists.
- `debian-flatpak.sh` — Flatpak, Flathub, and a Flatpak upgrade.
- `debian-snap.sh` — Snap, plus the Qubes snap helper on a Qubes template, then the Grafana snap.

### Fedora

- `fedora-grok-build.sh` — Grok Build desktop app from the dnf repo at `downloads.cursor.com`. The package name is `cursor`.
- `fedora-grok-build-agent.sh` — Grok Build CLI, same installer as Ubuntu.
- `fedora-grok-bot.sh` — Grok Bot from its dnf repo.
- `fedora-chrome.sh` — Google Chrome from the Fedora workstation repos.
- `fedora-edge.sh` — Microsoft Edge.
- `fedora-vscode.sh` — Visual Studio Code yum repo, if it is not already configured.
- `fedora-dropbox.sh` — A pinned nautilus-dropbox rpm.
- `fedora-antigravity.sh` — Antigravity from its rpm repo.
- `fedora-rclone.sh` — rclone's install script.
- `fedora-flatpak.sh` — Flatpak, Flathub, and a Flatpak upgrade.
- `fedora-snap.sh` — Snap, plus the Qubes snap helper on a Qubes template, then the Grafana snap.

### Other

- `kimi-code.sh` — Kimi Code's install script.
- `obsidian-user-flatpak.sh` — Obsidian from Flathub for the current user, then launches it.
- `update_certs.sh` — Re-download the public signing keys checked into this repo (Edge, Chrome, Beyond Compare, Dropbox, LibreWolf).

### Removed names

The old wrapper names were removed. They no longer run anything. Use the Grok Build scripts.

- `ubuntu-cursor.sh` — removed; use `ubuntu-grok-build.sh`
- `ubuntu-cursor-agent.sh` — removed; use `ubuntu-grok-build-agent.sh`
- `debian-cursor.sh` — removed; use `debian-grok-build.sh`
- `debian-cursor-agent.sh` — removed; use `debian-grok-build-agent.sh`
- `fedora-cursor.sh` — removed; use `fedora-grok-build.sh`
- `fedora-cursor-agent.sh` — removed; use `fedora-grok-build-agent.sh`

## Names that still say Cursor

These stay because they are still the real names, not the product title:

- Apt package `cursor`, vendor keyring `/usr/share/keyrings/anysphere.gpg`, and Deb822 source `/etc/apt/sources.list.d/cursor.sources` (falls back to `cursor.list` when `apt modernize-sources` is missing). Older scripts used `/etc/apt/keyrings/cursor.gpg` + `cursor.list`; mixing those with the vendor paths makes apt report `Conflicting values set for option Signed-By`.
- `ubuntu-grok-build.sh` and `debian-grok-build.sh` self-heal on every run: they remove duplicate `downloads.cursor.com/aptrepo` entries (including `cursor-apparmor.*`), drop stale keyrings under `/etc/apt/keyrings` and `trusted.gpg.d`, refresh `anysphere.gpg`, then write one matching source before `apt-get update`.
- The apt and dnf URLs under `https://downloads.cursor.com/`, and the key `https://downloads.cursor.com/keys/anysphere.asc`.
- The dnf repo id `[cursor]` and `name=Cursor` in `/etc/yum.repos.d/cursor.repo`. That block is copied from the Grok Build install doc.
- Grok Bot's feed host `api2.cursor.sh` and its downloads under `downloads.cursor.com`. `fedora-grok-bot.sh` uses `https://downloads.cursor.com/yumrepo/grok-bot`.
- The CLI still installs `agent` next to `grok`. The old Cursor CLI binary name `cursor-agent` is what the vendor doc says to update with `cursor-agent update --channel grok`.
- `libXcursor-devel-0` in `fedora-template.sh` is the X11 cursor library, not Grok Build.
