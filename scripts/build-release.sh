#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
. ./reader-shell/runtime.lock
. ./scripts/fetch.sh
version=$(cat VERSION)
project_dir=$PWD
mkdir -p build/runtime-cache dist
stage=$(mktemp -d "$PWD/build/.release.XXXXXX")
trap 'rm -rf -- "$stage"' EXIT
app="$stage/applications/.pokopds"
mkdir -p "$app"
tests/launcher_test.sh
for target in pocketbook pocketbookhf; do
    scripts/assemble-reader-shell.sh "$app/$target" "$target"
done
scripts/assemble-reader-shell.sh "$stage/desktop"
(
    cd "$stage/desktop"
    KO_HOME="$stage/test-state" ./luajit "$project_dir/tests/device_profiles.lua" "$app"
)
cp device-runtime/PokOPDS.app "$stage/applications/"
cp VERSION LICENSE THIRD_PARTY.md "$app/"
cp assets/desktop_app_pokopds.bmp assets/desktop_app_pokopds_f.bmp "$app/"
cp -R vendor/lucide "$app/"
cache="$PWD/build/runtime-cache"
fetch "$cache/koreader.tar.gz" "https://codeload.github.com/koreader/koreader/tar.gz/$RUNTIME_COMMIT" "$RUNTIME_SOURCE_SHA256"
fetch "$cache/koreader-base.tar.gz" "https://codeload.github.com/koreader/koreader-base/tar.gz/$BASE_COMMIT" "$BASE_SOURCE_SHA256"
fetch "$cache/crengine.tar.gz" "https://codeload.github.com/koreader/crengine/tar.gz/$CRENGINE_COMMIT" "$CRENGINE_SOURCE_SHA256"
fetch "$cache/koreader-fonts.tar.gz" "https://codeload.github.com/koreader/koreader-fonts/tar.gz/$FONTS_COMMIT" "$FONTS_SOURCE_SHA256"
name=PokOPDS-$version
# Produce a fresh ZIP so stale files from previous builds cannot survive.
(
    cd "$stage"
    zip -q -X -r "$name.zip" applications
)
python3 tests/verify_package.py "$stage/$name.zip"
# Preserve the exact build inputs when upstream rotates the nightly downloads.
tar --owner=0 --group=0 --exclude=__pycache__ --exclude='*.pyc' -czf "$stage/$name-source.tar.gz" \
    LICENSE VERSION README.md PORTING.md THIRD_PARTY.md .gitignore \
    scripts tests device-runtime reader-shell vendor/lucide assets \
    build/runtime-cache/koreader.tar.gz build/runtime-cache/koreader-base.tar.gz \
    build/runtime-cache/crengine.tar.gz build/runtime-cache/koreader-fonts.tar.gz \
    build/runtime-cache/koreader-pocketbook-"$RUNTIME_VERSION".tar.xz \
    build/runtime-cache/koreader-pocketbookhf-"$RUNTIME_VERSION".tar.xz \
    build/runtime-cache/koreader-linux-x86_64-"$RUNTIME_VERSION".tar.xz
(
    cd "$stage"
    sha256sum "$name.zip" "$name-source.tar.gz" > SHA256SUMS
)
mv "$stage/$name.zip" "$stage/$name-source.tar.gz" "$stage/SHA256SUMS" dist/
(cd dist && sha256sum -c SHA256SUMS)
