#!/bin/zsh
# Capture one App Store screenshot from the simulator (silent, demo save).
#   Tools/shoot.sh <name> <seconds> [launch args…]
# Saves Marketing/Screenshots/raw/<name>.png at the simulator's native size.
set -e
cd "$(dirname "$0")/.."
SIM=${SIM:-D5393711-DAB9-41B9-8829-8DC8B87E1E10}
name=$1; wait=$2; shift 2
xcrun simctl terminate "$SIM" com.brucegao.knotbloom 2>/dev/null || true
xcrun simctl launch "$SIM" com.brucegao.knotbloom -sound NO -noOpening YES -demoProgress YES "$@" >/dev/null
sleep "$wait"
xcrun simctl io "$SIM" screenshot "Marketing/Screenshots/raw/$name.png" >/dev/null 2>&1
echo "$name"
