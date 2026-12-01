#!/usr/bin/env bash
set -euo pipefail
# Deprecated name. The Cursor agent CLI is now the Grok Build CLI.
# This runs fedora-grok-build-agent.sh.
echo "fedora-cursor-agent.sh is deprecated. The Cursor agent CLI is now the Grok Build CLI; running fedora-grok-build-agent.sh." >&2
script_dir=$(dirname -- "$0")
script_dir=$(unset CDPATH; cd -- "$script_dir" && pwd)
exec "$script_dir/fedora-grok-build-agent.sh" "$@"
