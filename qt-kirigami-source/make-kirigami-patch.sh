#!/bin/sh
# Remakes kirigami-6.13.0-domaru.patch: the one change Domaru for Windows makes to KDE Kirigami 6.13.0 so it compiles
# with MinGW clang. It is the same edit as Domaru's build script (tools/winlab/kirigami.ps1) makes to
# src/platform/platformtheme.h; nothing else in Kirigami changes.
#
# Run it in a folder that holds kirigami-6.13.0.tar.xz (https://download.kde.org/stable/frameworks/6.13/):
#   sh make-kirigami-patch.sh
# Apply the patch inside the unpacked source with: patch -p1 < kirigami-6.13.0-domaru.patch
set -eu
v=6.13.0
f=src/platform/platformtheme.h
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
tar -xJf "kirigami-$v.tar.xz" -C "$work" "kirigami-$v/$f"
mkdir -p "$work/a/$(dirname "$f")" "$work/b/$(dirname "$f")"
cp "$work/kirigami-$v/$f" "$work/a/$f"

marker='using FontChangedEvent = PropertyChangedEvent<QFont>;'
grep -qF "$marker" "$work/a/$f" || { echo "platformtheme.h has changed; review the patch" >&2; exit 1; }

awk -v marker="$marker" '
  { sub(/class KIRIGAMIPLATFORM_EXPORT PropertyChangedEvent/, "class PropertyChangedEvent") }
  $0 == marker {
    print
    print "// Domaru lab patch (MinGW clang): the specializations platformtheme.cpp defines, declared before any use."
    n = split("DataChangedEvent ColorSetChangedEvent ColorGroupChangedEvent ColorChangedEvent FontChangedEvent", names, " ")
    for (i = 1; i <= n; i++) { print "template<>"; print "KIRIGAMIPLATFORM_EXPORT QEvent::Type " names[i] "::type;" }
    next
  }
  { print }
' "$work/a/$f" > "$work/b/$f"

(cd "$work" && diff -u "a/$f" "b/$f" || true) | sed "1s|^--- .*|--- a/$f|; 2s|^+++ .*|+++ b/$f|" > "kirigami-$v-domaru.patch"
echo "Wrote kirigami-$v-domaru.patch"
