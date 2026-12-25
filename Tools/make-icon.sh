#!/bin/zsh
# Regenerates the app icons from the tulip picture data.
set -e
cd "$(dirname "$0")/.."
mkdir -p Tools/out
swiftc -O -o Tools/out/make-icon Knotbloom/Model/*.swift Knotbloom/Data/*.swift Tools/icon/main.swift 2>&1 | grep -E "error" | head -20
Tools/out/make-icon Knotbloom/Assets.xcassets/AppIcon.appiconset
