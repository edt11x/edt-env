#!/bin/bash
set -e
set -x
cd /tmp
URL=$(curl -s https://api.github.com/repos/obsidianmd/obsidian-releases/releases/latest | grep -o 'https://[^"]*amd64\.deb' | head -1)
wget "$URL"
sudo apt install ./obsidian_*_amd64.deb
