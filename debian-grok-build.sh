#!/bin/bash
# Install the Grok Build desktop app (formerly Cursor).
# The apt package, keyring file, and repository URL still use the Cursor names.
# https://docs.grok.com/build/agents-window/get-started/quickstart

# Add the Grok Build GPG key
curl -fsSL https://downloads.cursor.com/keys/anysphere.asc | gpg --dearmor | sudo tee /etc/apt/keyrings/cursor.gpg > /dev/null

# Add the Grok Build repository
echo "deb [arch=amd64,arm64 signed-by=/etc/apt/keyrings/cursor.gpg] https://downloads.cursor.com/aptrepo stable main" | sudo tee /etc/apt/sources.list.d/cursor.list > /dev/null

# Update and install. The package name is still cursor.
sudo apt update
sudo apt install -y cursor
