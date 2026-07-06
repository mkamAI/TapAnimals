#!/usr/bin/env bash
# -------------------------------------------------------
# run_tests.sh — generate project + run unit tests
# Usage:  bash run_tests.sh
# -------------------------------------------------------
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
echo "📁 Project: $PROJECT_DIR"

# ── 1. Check for xcodegen ──────────────────────────────
if ! command -v xcodegen &>/dev/null; then
    echo ""
    echo "⚠️  xcodegen not found. Installing via Homebrew..."
    if ! command -v brew &>/dev/null; then
        echo "❌ Homebrew is not installed. Please install it from https://brew.sh then re-run."
        exit 1
    fi
    brew install xcodegen
fi

# ── 2. Generate .xcodeproj ─────────────────────────────
echo ""
echo "🔨 Generating Xcode project..."
cd "$PROJECT_DIR"
xcodegen generate

# ── 3. Pick a simulator ───────────────────────────────
SIMULATOR=$(xcrun simctl list devices available -j \
    | python3 -c "
import json, sys
data = json.load(sys.stdin)
for runtime, devices in data['devices'].items():
    if 'iOS' in runtime:
        for d in devices:
            if 'iPhone' in d['name'] and d['isAvailable']:
                print(d['udid'])
                sys.exit(0)
print('')
")

if [ -z "$SIMULATOR" ]; then
    echo "❌ No available iPhone simulator found. Open Xcode → Window → Devices and Simulators and add one."
    exit 1
fi

SIM_NAME=$(xcrun simctl list devices available -j \
    | python3 -c "
import json, sys
data = json.load(sys.stdin)
for runtime, devices in data['devices'].items():
    if 'iOS' in runtime:
        for d in devices:
            if d['udid'] == '$SIMULATOR':
                print(d['name'])
                sys.exit(0)
")
echo "📱 Using simulator: $SIM_NAME ($SIMULATOR)"

# ── 4. Run unit tests ─────────────────────────────────
echo ""
echo "🧪 Running TapAnimalsTests..."
xcodebuild test \
    -project TapAnimals.xcodeproj \
    -scheme TapAnimals \
    -destination "id=$SIMULATOR" \
    -only-testing:TapAnimalsTests \
    2>&1 | xcpretty --color || xcodebuild test \
        -project TapAnimals.xcodeproj \
        -scheme TapAnimals \
        -destination "id=$SIMULATOR" \
        -only-testing:TapAnimalsTests

echo ""
echo "✅ Done!"
