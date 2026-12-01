#!/usr/bin/env bash
set -euo pipefail

# Install the Grok Build desktop app.
# Apt package, keyring, and repo filenames still use the vendor Cursor names.
# https://docs.grok.com/build/agents-window/get-started/quickstart
#
# The cursor .deb postinst writes:
#   Signed-By: /usr/share/keyrings/anysphere.gpg
#   /etc/apt/sources.list.d/cursor.sources  (Deb822 when apt modernize-sources exists)
# Older edt-env scripts used /etc/apt/keyrings/cursor.gpg + cursor.list. Having both
# sources for https://downloads.cursor.com/aptrepo with different Signed-By paths
# makes apt fail with: Conflicting values set for option Signed-By.

CURSOR_APT_URI='https://downloads.cursor.com/aptrepo'
CURSOR_KEY_URL='https://downloads.cursor.com/keys/anysphere.asc'
CURSOR_KEYRING='/usr/share/keyrings/anysphere.gpg'
CURSOR_SOURCES='/etc/apt/sources.list.d/cursor.sources'
CURSOR_LIST='/etc/apt/sources.list.d/cursor.list'
# Short key id of Anysphere Inc <security@anysphere.co> (fingerprint …62E492D6).
CURSOR_APT_KEY_ID='62E492D6'

remove_cursor_apt_sources() {
	local f
	# Drop whole drop-in files that configure the Grok Build / Cursor aptrepo.
	# Match aptrepo only — do not touch Grok Bot sources under downloads.cursor.com/grokbot.
	shopt -s nullglob
	for f in /etc/apt/sources.list.d/*.list /etc/apt/sources.list.d/*.sources \
		/etc/apt/sources.list.d/*.list.disabled /etc/apt/sources.list.d/*.sources.disabled \
		/etc/apt/sources.list.d/*.list.save /etc/apt/sources.list.d/*.sources.save; do
		if grep -Fq "$CURSOR_APT_URI" "$f" 2>/dev/null; then
			sudo rm -f "$f"
		fi
	done
	shopt -u nullglob

	# Strip matching lines from the main sources.list if present.
	if [[ -f /etc/apt/sources.list ]] && grep -Fq "$CURSOR_APT_URI" /etc/apt/sources.list; then
		sudo sed -i "\|${CURSOR_APT_URI}|d" /etc/apt/sources.list
	fi
}

remove_stale_cursor_keyrings() {
	# Vendor path is /usr/share/keyrings/anysphere.gpg; remove every other leftover.
	sudo rm -f \
		/etc/apt/keyrings/cursor.gpg \
		/etc/apt/keyrings/anysphere.gpg \
		/etc/apt/keyrings/cursor.asc \
		/etc/apt/keyrings/anysphere.asc \
		/usr/share/keyrings/cursor.gpg \
		/etc/apt/trusted.gpg.d/anysphere.gpg \
		/etc/apt/trusted.gpg.d/cursor.gpg \
		/etc/apt/trusted.gpg.d/anysphere.asc \
		/etc/apt/trusted.gpg.d/cursor.asc

	# Deprecated apt-key global keyring entry, if any.
	if command -v apt-key >/dev/null 2>&1; then
		if apt-key list 2>/dev/null | grep -Fq "$CURSOR_APT_KEY_ID"; then
			sudo apt-key del "$CURSOR_APT_KEY_ID" >/dev/null 2>&1 || true
		fi
	fi
	if [[ -f /etc/apt/trusted.gpg ]]; then
		sudo gpg --batch --yes --no-default-keyring --keyring /etc/apt/trusted.gpg \
			--delete-keys "$CURSOR_APT_KEY_ID" >/dev/null 2>&1 || true
	fi
}

install_cursor_keyring() {
	sudo install -d -m 0755 /usr/share/keyrings
	curl -fsSL "$CURSOR_KEY_URL" \
		| gpg --dearmor \
		| sudo tee "$CURSOR_KEYRING" >/dev/null
	sudo chmod 0644 "$CURSOR_KEYRING"
}

write_cursor_apt_source() {
	# Prefer the same Deb822 file the vendor postinst writes when modernize-sources exists.
	if apt modernize-sources --help >/dev/null 2>&1; then
		sudo tee "$CURSOR_SOURCES" >/dev/null <<EOF
### THIS FILE IS AUTOMATICALLY CONFIGURED ###
# You may comment out this entry, but any other modifications may be lost.
Types: deb
URIs: ${CURSOR_APT_URI}
Suites: stable
Components: main
Architectures: amd64,arm64
Signed-By: ${CURSOR_KEYRING}
EOF
		sudo rm -f "$CURSOR_LIST"
	else
		echo "deb [arch=amd64,arm64 signed-by=${CURSOR_KEYRING}] ${CURSOR_APT_URI} stable main" \
			| sudo tee "$CURSOR_LIST" >/dev/null
		sudo rm -f "$CURSOR_SOURCES"
	fi
}

remove_cursor_apt_sources
remove_stale_cursor_keyrings
install_cursor_keyring
write_cursor_apt_source

sudo apt-get update
sudo apt-get install -y cursor
