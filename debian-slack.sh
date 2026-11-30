#!/usr/bin/env bash
set -euo pipefail
# 
# The native app is Slack's own `slack-desktop` package. It's a `.deb` that
# Slack publishes through its packagecloud apt repository, and it's x86-64
# only. Watch out for one name clash: the Debian package called plain `slack`
# is an unrelated admin tool, not the chat app.
# 
# Since you already install your other apps from their vendors' repos on that
# machine, I'd add Slack's the same way:
# 
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://packagecloud.io/slacktechnologies/slack/gpgkey | sudo gpg --dearmor -o /etc/apt/keyrings/slacktechnologies_slack-archive-keyring.gpg
echo 'deb [signed-by=/etc/apt/keyrings/slacktechnologies_slack-archive-keyring.gpg] https://packagecloud.io/slacktechnologies/slack/debian jessie main' | sudo tee /etc/apt/sources.list.d/slack.list
sudo apt update && sudo apt install slack-desktop
# 
# The `jessie` part is correct even on Debian 13. Slack publishes every Debian
# and Ubuntu build under that one suite name, and [people report the repo
# working on Debian 13](https://p.cweiske.de/870). The latest build in the repo
# right now is 4.53.292. After that, Slack updates come in with your normal
# `apt upgrade`, and you can launch it from the app menu or by running `slack`.
# 
# To undo it, run `sudo apt remove slack-desktop`, then delete the two files
# the commands created: `/etc/apt/sources.list.d/slack.list` and
# `/etc/apt/keyrings/slacktechnologies_slack-archive-keyring.gpg`. If you'd
# rather keep it sandboxed, Flathub has it as `com.slack.Slack`, but the `.deb`
# is Slack's own package.
echo "Done."
exit 0
