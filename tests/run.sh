#!/bin/sh
# Offline checks: Lua 5.1 syntax and luacheck. Any failure exits non-zero (CI goes red).
set -e
cd "$(dirname "$0")/.."
ADDON=$(ls *.toc | head -1 | sed 's/\.toc$//')
FILES=$(grep -E '\.lua$' "$ADDON.toc" | grep -v '^#' | tr -d '\r' | tr '\\' '/')
for f in $FILES; do luac -p "$f"; done
echo "luac -p OK"
luacheck . --formatter plain
echo "luacheck OK"
