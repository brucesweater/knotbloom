#!/bin/zsh
# Validates every picture and renders contact sheets into Tools/out/.
set -e
cd "$(dirname "$0")/.."
mkdir -p Tools/out
swiftc -O -o Tools/out/validate Knotbloom/Model/*.swift Knotbloom/Data/*.swift Tools/validate/main.swift 2>&1 | grep -E "error|warning: unre" | head -30
Tools/out/validate Tools/out
