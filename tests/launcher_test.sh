#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p build
root=$(mktemp -d "$PWD/build/.launcher.XXXXXX")
trap 'rm -rf -- "$root"' EXIT
mkdir -p "$root/lib" "$root/tmp"
base="$root/mnt/ext1/applications/.pokopds"
# Redirect the actual launcher into a fake reader. No device paths are writable here.
sed -e "s|/mnt/ext1|$root/mnt/ext1|g" -e "s|loader=/lib|loader=$root/lib|g" \
    -e "s|/tmp/pokopds|$root/tmp/pokopds|g" device-runtime/PokOPDS.app > "$root/start"
for target in pocketbook pocketbookhf; do
    mkdir -p "$base/$target/data"
    echo test > "$base/$target/data/ca-bundle.crt"
    cat > "$base/$target/luajit" <<'FAKE'
#!/bin/sh
set -eu
if [ "$1" = -e ]; then
    [ "${BROKEN:-}" != "${PWD##*/}" ]
    exit
fi
test "$1" = pokopds.lua
test -s "$SSL_CERT_FILE"
test -z "${KO_PATH_OPEN_BOOK:-}${POKOPDS_ALLOW_INSECURE_LOOPBACK:-}"
test "$KO_HOME" = "$ROOT/mnt/ext1/system/config/pokopds"
test "$POKOPDS_DOWNLOAD_DIR" = "$ROOT/mnt/ext1/Books/PokOPDS"
echo "${PWD##*/}" > "$ROOT/selected"
echo "${EXIT_CODE:-0}" > "$KO_EXIT_CODE"
FAKE
    chmod +x "$base/$target/luajit"
done
export ROOT="$root" KO_PATH_OPEN_BOOK=unrelated POKOPDS_ALLOW_INSECURE_LOOPBACK=1
if sh "$root/start"; then exit 1; fi
test ! -e "$root/selected"
ln -s /bin/sh "$root/lib/ld-linux.so.3"
sh "$root/start"
test "$(cat "$root/selected")" = pocketbook
ln -s /bin/sh "$root/lib/ld-linux-armhf.so.3"
sh "$root/start"
test "$(cat "$root/selected")" = pocketbookhf
BROKEN=pocketbookhf sh "$root/start"
test "$(cat "$root/selected")" = pocketbook
unlink "$root/lib/ld-linux.so.3"
sh "$root/start"
test "$(cat "$root/selected")" = pocketbookhf
status=0
EXIT_CODE=17 sh "$root/start" || status=$?
test "$status" = 17
test -z "$(ls -A "$root/tmp")"
echo "launcher-tests: ok"
