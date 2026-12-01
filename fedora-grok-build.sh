#!/usr/bin/env bash
set -euo pipefail

# Install the Grok Build desktop app (formerly Cursor).
# The repo file below is the vendor's, including name=Cursor and the cursor package.
# https://docs.grok.com/build/agents-window/get-started/quickstart

# Add the Grok Build repository
sudo tee /etc/yum.repos.d/cursor.repo << 'EOF'
[cursor]
name=Cursor
baseurl=https://downloads.cursor.com/yumrepo
enabled=1
gpgcheck=1
gpgkey=https://downloads.cursor.com/keys/anysphere.asc
EOF

# Install Grok Build. The package name is still cursor.
sudo dnf install -y cursor
