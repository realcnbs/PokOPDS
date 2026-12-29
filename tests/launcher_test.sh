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
    -e "s|/tmp/pokopds|$root/tmp/pokopds|g" -e "s|/ebrmain/|$root/ebrmain/|g" \
    -e 's/remaining=120/remaining=2/' device-runtime/PokOPDS.app > "$root/start"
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
test "$POKOPDS_COMPATIBILITY_TARGET" = "${PWD##*/}"
if [ "${RESTART:-}" ]; then
    echo start >> "$ROOT/starts"
    if [ "$(wc -l < "$ROOT/starts")" = 1 ]; then
        echo 85 > "$KO_EXIT_CODE"
        exit 0
    fi
    test ! -e "$KO_EXIT_CODE"
fi
test -s "$SSL_CERT_FILE"
test -z "${KO_PATH_OPEN_BOOK:-}${POKOPDS_ALLOW_INSECURE_LOOPBACK:-}"
test "$KO_HOME" = "$ROOT/mnt/ext1/system/config/pokopds"
test "$POKOPDS_DOWNLOAD_DIR" = "$ROOT/mnt/ext1/Books/PokOPDS"
test "$POKOPDS_SCAN_REQUEST" = "$ROOT/mnt/ext1/applications/.pokopds/scan.pending"
if [ "${DOWNLOADED:-}" ]; then : > "$POKOPDS_SCAN_REQUEST"; fi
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
RESTART=1 sh "$root/start"
test "$(wc -l < "$root/starts")" = 2
status=0
EXIT_CODE=85 sh "$root/start" || status=$?
test "$status" = 85
DOWNLOADED=1 sh "$root/start"
grep -q 'scanner unavailable' "$base/launch.log"
test -f "$base/scan.pending"
mkdir -p "$root/ebrmain/cramfs/bin" "$root/bin"
cat > "$root/bin/pidof" <<'FAKE'
#!/bin/sh
test "$1" = scanner.app && test -n "${BUSY:-}"
FAKE
scanner="$root/ebrmain/cramfs/bin/scanner.app"
cat > "$scanner" <<'FAKE'
#!/bin/sh
case "${LD_LIBRARY_PATH:-}" in *.pokopds*) exit 1 ;; esac
echo run >> "$ROOT/scans"
echo "private book name"
if [ -z "${STALL:-}" ]; then echo "Scan finished"; fi
exec sleep 30
FAKE
chmod +x "$root/bin/pidof" "$scanner"
export PATH="$root/bin:$PATH"
BUSY=1 sh "$root/start"
test -f "$base/scan.pending"
test ! -e "$root/scans"
sh "$root/start"
grep -q 'Library scan finished' "$base/launch.log"
if grep -q 'private book name' "$base/launch.log"; then exit 1; fi
test ! -e "$base/scan.pending"
sh "$root/start"
test "$(wc -l < "$root/scans")" = 1
mkdir -p "$root/ebrmain/bin"
mv "$scanner" "$root/ebrmain/bin/scanner.app"
DOWNLOADED=1 STALL=1 sh "$root/start"
grep -q 'Library scan unconfirmed' "$base/launch.log"
test "$(wc -l < "$root/scans")" = 2
test -z "$(ls -A "$root/tmp")"
echo "launcher-tests: ok"
