#!/usr/bin/env bash
# Rebrand LubanLock -> SecretSnap (package IDs, project names, in-app copy).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
IOS="$ROOT/iOS"
ANDROID="$ROOT/Android"

replace_in_files() {
  local dir="$1"
  shift
  local patterns=("$@")
  if [[ ! -d "$dir" ]]; then return 0; fi
  find "$dir" -type f \( \
    -name '*.swift' -o -name '*.kt' -o -name '*.kts' -o -name '*.xml' -o -name '*.pro' \
    -o -name '*.yml' -o -name '*.yaml' -o -name '*.sh' -o -name '*.md' -o -name '*.csv' \
    -o -name '*.json' -o -name '*.xcstrings' -o -name '*.plist' -o -name '*.xcconfig' \
    -o -name '*.gradle' -o -name '*.properties' -o -name '*.py' -o -name '*.html' \
  \) ! -path '*/DerivedData/*' ! -path '*/.git/*' ! -path '*/build/*' ! -path '*/node_modules/*' \
    -print0 | while IFS= read -r -d '' f; do
    for pat in "${patterns[@]}"; do
      perl -pi -e "$pat" "$f" 2>/dev/null || true
    done
  done
}

echo "==> Android: move Kotlin/Java packages"
move_pkg_tree() {
  local base="$1"
  local src="$base/com/lubanlock/app"
  local dst_parent="$base/com/secretsnap"
  if [[ -d "$src" ]]; then
    mkdir -p "$dst_parent"
    if [[ -d "$dst_parent/app" ]]; then
      echo "skip existing $dst_parent/app"
    else
      mv "$src" "$dst_parent/app"
    fi
    rmdir "$base/com/lubanlock" 2>/dev/null || true
  fi
}

while IFS= read -r base; do
  move_pkg_tree "$base"
done < <(find "$ANDROID/app/src" -type d -name 'java' -o -type d -name 'kotlin' | sort -u)

echo "==> Android: rename Room schema dirs"
for old in "$ANDROID/app/schemas"/com.lubanlock.app.*; do
  [[ -e "$old" ]] || continue
  new="${old/com.lubanlock.app/com.secretsnap.app}"
  if [[ ! -e "$new" ]]; then
    mv "$old" "$new"
  fi
done

echo "==> Android: namespace + text replace"
perl -pi -e 's/namespace = "com\.lubanlock\.app"/namespace = "com.secretsnap.app"/' "$ANDROID/app/build.gradle.kts"
replace_in_files "$ANDROID" \
  's/com\.lubanlock\.app/com.secretsnap.app/g' \
  's/Luban Lock/SecretSnap/g' \
  's/LubanLock/SecretSnap/g' \
  's/鲁班锁/SecretSnap/g' \
  's/ルバンロック/SecretSnap/g' \
  's/루반 락/SecretSnap/g'

echo "==> iOS: rename directories"
if [[ -d "$IOS/LubanLock" && ! -d "$IOS/SecretSnap" ]]; then
  mv "$IOS/LubanLock" "$IOS/SecretSnap"
fi
if [[ -d "$IOS/LubanLockTests" && ! -d "$IOS/SecretSnapTests" ]]; then
  mv "$IOS/LubanLockTests" "$IOS/SecretSnapTests"
fi
if [[ -d "$IOS/LubanLockUITests" && ! -d "$IOS/SecretSnapUITests" ]]; then
  mv "$IOS/LubanLockUITests" "$IOS/SecretSnapUITests"
fi

if [[ -f "$IOS/SecretSnap/App/LubanLockApp.swift" ]]; then
  mv "$IOS/SecretSnap/App/LubanLockApp.swift" "$IOS/SecretSnap/App/SecretSnapApp.swift"
fi
if [[ -f "$IOS/SecretSnap/Resources/LubanLock.entitlements" ]]; then
  mv "$IOS/SecretSnap/Resources/LubanLock.entitlements" "$IOS/SecretSnap/Resources/SecretSnap.entitlements"
fi

echo "==> iOS: update project.yml"
if [[ -f "$IOS/project.yml" ]]; then
  perl -pi -e '
    s/^name: LubanLock/name: SecretSnap/;
    s/\bLubanLockTests\b/SecretSnapTests/g;
    s/\bLubanLockUITests\b/SecretSnapUITests/g;
    s/\bLubanLock:/SecretSnap:/g;
    s/- path: LubanLock/- path: SecretSnap/g;
    s/- path: LubanLockTests/- path: SecretSnapTests/g;
    s/- path: LubanLockUITests/- path: SecretSnapUITests/g;
    s/LubanLock\/Resources/SecretSnap\/Resources/g;
    s/LubanLock\.entitlements/SecretSnap.entitlements/g;
    s/LubanLock\.app/SecretSnap.app/g;
    s/target: LubanLock/target: SecretSnap/g;
    s/- LubanLock/- SecretSnap/g;
    s/TEST_TARGET_NAME: LubanLock/TEST_TARGET_NAME: SecretSnap/g;
  ' "$IOS/project.yml"
fi

echo "==> iOS: text replace"
replace_in_files "$IOS" \
  's/struct LubanLockApp/struct SecretSnapApp/g' \
  's/Luban Lock/SecretSnap/g' \
  's/LubanLock/SecretSnap/g' \
  's/鲁班锁/SecretSnap/g' \
  's/ルバンロック/SecretSnap/g' \
  's/루반 락/SecretSnap/g' \
  's/com\.lubanlock\.app/com.secretsnap.app/g'

echo "==> Repo: CI, docs, website app copy"
replace_in_files "$ROOT/.github" \
  's/Luban Lock/SecretSnap/g' \
  's/LubanLock/SecretSnap/g' \
  's/com\.lubanlock\.app/com.secretsnap.app/g' \
  's/IOS\/LubanLock/IOS\/SecretSnap/g'

replace_in_files "$ROOT/website/secretsnap/locales" \
  's/Luban Lock/SecretSnap/g' \
  's/LubanLock/SecretSnap/g' \
  's/鲁班锁/SecretSnap/g'

replace_in_files "$ROOT/ANDROID_MIGRATION.md" \
  's/Luban Lock/SecretSnap/g' \
  's/LubanLock/SecretSnap/g'

# Remove stale xcodeproj before regen
rm -rf "$IOS/LubanLock.xcodeproj"

echo "==> xcodegen"
if command -v xcodegen >/dev/null 2>&1; then
  (cd "$IOS" && xcodegen generate)
else
  echo "warn: xcodegen not found; run manually in iOS/"
fi

echo "Done."
