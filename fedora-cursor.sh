#!/usr/bin/env bash
set -euo pipefail
# Deprecated name. Cursor is now Grok Build. This runs fedora-grok-build.sh.
echo "fedora-cursor.sh is deprecated. Cursor is now Grok Build; running fedora-grok-build.sh." >&2
script_dir=$(dirname -- "$0")
script_dir=$(unset CDPATH; cd -- "$script_dir" && pwd)
exec "$script_dir/fedora-grok-build.sh" "$@"
