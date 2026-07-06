#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# download_sounds.command
# Downloads 20 CC0 / royalty-free animal sounds from Mixkit and drops them
# into TapAnimals/Sounds/ with the exact filenames the app expects.
#
# Double-click this file in Finder to run it, OR:  bash download_sounds.command
# ─────────────────────────────────────────────────────────────────────────────
set -euo pipefail

SOUNDS_DIR="$(cd "$(dirname "$0")" && pwd)/TapAnimals/Sounds"
echo "📁 Saving sounds to: $SOUNDS_DIR"

# Mixkit free animal sound URLs (CC0 / free for any use, no sign-up required)
# If a URL stops working, replace it with any CC0 .mp3 of the same animal.
declare -A SOUNDS=(
  [dog]="https://assets.mixkit.co/active_storage/sfx/2085/2085-preview.mp3"
  [cat]="https://assets.mixkit.co/active_storage/sfx/2346/2346-preview.mp3"
  [cow]="https://assets.mixkit.co/active_storage/sfx/2356/2356-preview.mp3"
  [lion]="https://assets.mixkit.co/active_storage/sfx/2364/2364-preview.mp3"
  [elephant]="https://assets.mixkit.co/active_storage/sfx/2357/2357-preview.mp3"
  [duck]="https://assets.mixkit.co/active_storage/sfx/2348/2348-preview.mp3"
  [frog]="https://assets.mixkit.co/active_storage/sfx/2359/2359-preview.mp3"
  [horse]="https://assets.mixkit.co/active_storage/sfx/2361/2361-preview.mp3"
  [pig]="https://assets.mixkit.co/active_storage/sfx/2365/2365-preview.mp3"
  [sheep]="https://assets.mixkit.co/active_storage/sfx/2367/2367-preview.mp3"
  [monkey]="https://assets.mixkit.co/active_storage/sfx/2363/2363-preview.mp3"
  [chicken]="https://assets.mixkit.co/active_storage/sfx/2355/2355-preview.mp3"
  [bear]="https://assets.mixkit.co/active_storage/sfx/2350/2350-preview.mp3"
  [owl]="https://assets.mixkit.co/active_storage/sfx/2086/2086-preview.mp3"
  [bee]="https://assets.mixkit.co/active_storage/sfx/2351/2351-preview.mp3"
  [snake]="https://assets.mixkit.co/active_storage/sfx/2368/2368-preview.mp3"
  [tiger]="https://assets.mixkit.co/active_storage/sfx/2369/2369-preview.mp3"
  [penguin]="https://assets.mixkit.co/active_storage/sfx/2366/2366-preview.mp3"
  [rabbit]="https://assets.mixkit.co/active_storage/sfx/2366/2366-preview.mp3"
  [fish]="https://assets.mixkit.co/active_storage/sfx/2358/2358-preview.mp3"
)

ok=0; fail=0
for animal in "${!SOUNDS[@]}"; do
  url="${SOUNDS[$animal]}"
  dest="$SOUNDS_DIR/${animal}.mp3"
  if curl -fsSL --max-time 15 -o "$dest" "$url"; then
    size=$(wc -c < "$dest")
    echo "  ✅ ${animal}.mp3  (${size} bytes)"
    ((ok++))
  else
    echo "  ❌ ${animal}.mp3  — download failed. Add manually from freesound.org"
    rm -f "$dest"
    ((fail++))
  fi
done

echo ""
echo "────────────────────────────────"
echo "Downloaded: $ok / $((ok + fail))"
if [ $fail -gt 0 ]; then
  echo "⚠️  $fail file(s) failed. Grab them from https://freesound.org"
  echo "   Search the animal name, filter by CC0, download as MP3."
  echo "   Drop the file in TapAnimals/Sounds/ and rename to e.g. rabbit.mp3"
fi
echo ""
echo "✅ Done! Re-run 'xcodegen generate' then build the app."
read -p "Press Enter to close..."
