#!/usr/bin/env bash
set -euo pipefail

# Grok Build CLI: the unified Grok CLI and Cursor CLI (the `grok` and `agent` commands).
# The installer is not Fedora-specific; it supports linux-x86_64 and linux-aarch64.
# https://docs.grok.com/build/whats-new
curl -fsSL https://x.ai/cli/unified/install.sh | bash

if [[ -x "${HOME}/.local/bin/grok" ]]; then
    "${HOME}/.local/bin/grok" --version
elif command -v grok >/dev/null 2>&1; then
    grok --version
else
    echo "Grok Build CLI installed. Open a new shell if grok is not on PATH."
fi

echo "Done."
exit 0
