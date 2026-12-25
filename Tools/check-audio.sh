#!/bin/zsh
# Offline audio check: compiles the synth for macOS, renders each world's music, prints levels.
set -e
cd "$(dirname "$0")/.."
mkdir -p Tools/out
swiftc -O -D DEBUG -o Tools/out/check-audio Knotbloom/Audio/Synth.swift Tools/audio/main.swift 2>&1 | grep -E "error" | head -20
Tools/out/check-audio
