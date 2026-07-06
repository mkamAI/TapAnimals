#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
echo "📁 Project: $PROJECT_DIR"
cd "$PROJECT_DIR"

# ── 1. xcodegen ────────────────────────────────────────
if ! command -v xcodegen &>/dev/null; then
    echo "⚠️  Installing xcodegen..."
    brew install xcodegen
fi

echo ""
echo "🔨 Generating Xcode project..."
xcodegen generate

# ── 2. Pick simulator ─────────────────────────────────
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
    echo "❌ No available iPhone simulator found."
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
echo "📱 Simulator: $SIM_NAME ($SIMULATOR)"

# ── 3. Run tests ───────────────────────────────────────
echo ""
echo "🧪 Running unit tests..."
xcodebuild test \
    -project TapAnimals.xcodeproj \
    -scheme TapAnimals \
    -destination "id=$SIMULATOR" \
    -only-testing:TapAnimalsTests \
    | grep -E "(Test Case|passed|failed|error:|Build succeeded|Build FAILED|Executed)" \
    || true

echo ""
echo "✅ Done. Check above for results."
read -p "Press Enter to close..."
