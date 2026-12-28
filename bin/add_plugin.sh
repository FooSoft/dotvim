#!/bin/bash
set -euo pipefail

usage() {
    printf 'Usage: %s [--opt] <url> [name]\n' "$(basename -- "$0")" >&2
    printf '  --opt  install under pack/plugins/opt (load with packadd) instead of start\n' >&2
    exit 1
}

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."

KIND=start
if [ "${1:-}" = "--opt" ]; then
    KIND=opt
    shift
fi
if [ $# -lt 1 ] || [ $# -gt 2 ]; then
    usage
fi

URL="$1"
NAME="${2:-$(basename -- "${URL%/}" .git)}"
if [[ ! "$NAME" =~ ^[A-Za-z0-9._-]+$ ]] || [ "$NAME" = "." ] || [ "$NAME" = ".." ]; then
    printf 'Invalid plugin name: %s\n' "$NAME" >&2
    exit 1
fi

PLUGIN_PATH="pack/plugins/$KIND/$NAME"
for existing in pack/plugins/*/"$NAME"; do
    if [ -e "$existing" ]; then
        printf 'Plugin already exists: %s\n' "$existing" >&2
        exit 1
    fi
done

git submodule add --name "$PLUGIN_PATH" --depth 1 -- "$URL" "$PLUGIN_PATH"
git config -f .gitmodules "submodule.$PLUGIN_PATH.shallow" true
git config -f .gitmodules "submodule.$PLUGIN_PATH.ignore" dirty
git add .gitmodules "$PLUGIN_PATH"

if [ -d "$PLUGIN_PATH/doc" ]; then
    nvim --headless --clean -c "helptags $PLUGIN_PATH/doc" -c 'qa'
fi

printf 'Added %s at %s (staged, not committed).\n' "$NAME" "$(git -C "$PLUGIN_PATH" rev-parse --short HEAD)"
if [ "$KIND" = opt ]; then
    printf "Load it with vim.cmd.packadd('%s') in lua/config/plugins.lua.\n" "$NAME"
fi
