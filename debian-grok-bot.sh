#!/usr/bin/env bash
set -euo pipefail

# Install Grok Bot, the Linux desktop app published for Grok Bot.
# This is not the Grok chat assistant, and it is not the Grok Build editor.
# The Grok chat assistant has no official Ubuntu package; see README.md.
#
# There is no hand-written apt source line in the vendor docs. The deployment
# doc says to read the current release from the feed and install debUrl.
# The .deb adds /etc/apt/sources.list.d/grok-bot.sources for later upgrades.
# https://docs.grok.com/grok-bot/deployment

case "$(dpkg --print-architecture)" in
    amd64) platform=linux-x64 ;;
    arm64) platform=linux-arm64 ;;
    *)
        echo "Grok Bot publishes Linux .deb packages for amd64 and arm64 only." >&2
        exit 1
        ;;
esac

feed_url="https://api2.cursor.sh/updates/api/download/stable/${platform}/sand"
feed_json=$(curl -fsSL "$feed_url")
deb_url=$(printf '%s\n' "$feed_json" | sed -n 's/.*"debUrl":"\([^"]*\)".*/\1/p')
case "$deb_url" in
    https://downloads.cursor.com/grokbot/*.deb) ;;
    *)
        echo "The Grok Bot release feed did not include a downloads.cursor.com debUrl." >&2
        exit 1
        ;;
esac

workdir=$(mktemp -d)
trap 'rm -rf "$workdir"' EXIT

curl -fsSL "$deb_url" -o "$workdir/grok-bot.deb"
sudo apt-get update
# apt, not apt-get: a local .deb needs apt so dependencies are installed with it.
sudo apt install -y "$workdir/grok-bot.deb"
echo "Done."
exit 0
