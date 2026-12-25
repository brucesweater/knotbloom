#!/bin/zsh
# Build, install and launch Knotbloom on a simulator, always silent.
#   Tools/run.sh [extra launch args…]     e.g.  Tools/run.sh -level koi -autosolve YES
# SIM overrides the device (default: iPhone 17 Pro Max, iOS 26.5).
set -e
cd "$(dirname "$0")/.."
SIM=${SIM:-D5393711-DAB9-41B9-8829-8DC8B87E1E10}
xcrun simctl boot "$SIM" 2>/dev/null || true
xcodebuild -project Knotbloom.xcodeproj -scheme Knotbloom -destination "platform=iOS Simulator,id=$SIM" \
  -derivedDataPath build/DD build 2>&1 | grep -E "error:|warning: .*swift|BUILD (SUCCEEDED|FAILED)" | sed "s|$PWD/||" | sort -u | head -40
xcrun simctl terminate "$SIM" com.brucegao.knotbloom 2>/dev/null || true
xcrun simctl install "$SIM" build/DD/Build/Products/Debug-iphonesimulator/Knotbloom.app
xcrun simctl launch "$SIM" com.brucegao.knotbloom -sound NO "$@" >/dev/null
echo "launched $*"
