#!/usr/bin/env bash
set -euo pipefail

# Install the Grok Build desktop app (formerly Cursor).
# The apt package, keyring file, and repository URL still use the Cursor names.
# https://docs.grok.com/build/agents-window/get-started/quickstart

# 1) Create keyrings dir if needed
sudo install -d -m 0755 /etc/apt/keyrings

# 2) Add the Grok Build apt key (dearmored) to a dedicated keyring
curl -fsSL https://downloads.cursor.com/keys/anysphere.asc \
  | gpg --dearmor \
  | sudo tee /etc/apt/keyrings/cursor.gpg > /dev/null

# 3) Add the Grok Build apt repository (ties it to that keyring)
echo "deb [arch=amd64,arm64 signed-by=/etc/apt/keyrings/cursor.gpg] https://downloads.cursor.com/aptrepo stable main" \
  | sudo tee /etc/apt/sources.list.d/cursor.list > /dev/null

# 4) Update and install. The package name is still cursor.
sudo apt-get update
sudo apt-get install -y cursor
