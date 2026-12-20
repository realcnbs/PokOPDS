#!/bin/sh
set -eu
umask 077
base=/mnt/ext1/applications/.pokopds
log="$base/launch.log"
unset KO_PATH_OPEN_BOOK POKOPDS_ALLOW_INSECURE_LOOPBACK
export LC_ALL=en_US.UTF-8
export POKOPDS_LIBRARY_ROOT=/mnt/ext1/Books
export POKOPDS_DOWNLOAD_DIR="$POKOPDS_LIBRARY_ROOT/PokOPDS"
export KO_HOME=/mnt/ext1/system/config/pokopds

# A 64-bit kernel can still run 32-bit InkView. Check the loader and actual library.
runtime=
for target in pocketbookhf pocketbook; do
    case "$target" in
        pocketbookhf) loader=/lib/ld-linux-armhf.so.3 ;;
        pocketbook) loader=/lib/ld-linux.so.3 ;;
    esac
    [ -x "$loader" ] && [ -x "$base/$target/luajit" ] || continue
    if (cd "$base/$target" && LD_LIBRARY_PATH="$base/$target/libs${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" \
        ./luajit -e 'require("setupkoenv"); require("ffi/inkview")') >/dev/null 2>&1; then
        runtime="$base/$target"
        break
    fi
done
if [ -z "$runtime" ]; then
    echo "No compatible PocketBook loader and InkView runtime. Check firmware and ZIP contents." > "$log"
    exit 1
fi

cd "$runtime"
export LD_LIBRARY_PATH="$runtime/libs${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export SSL_CERT_FILE="$runtime/data/ca-bundle.crt"
[ -s "$SSL_CERT_FILE" ] || { echo "Missing certificate bundle" > "$log"; exit 1; }
temp=$(mktemp -d /tmp/pokopds.XXXXXX)
export KO_EXIT_CODE="$temp/exit"
trap 'rm -f "$KO_EXIT_CODE" "$temp/error"; rmdir "$temp"' EXIT
# InkView destructors may override the process exit status. Device:exit records it.
echo "Starting PokOPDS ($target)" > "$log"
./luajit pokopds.lua > /dev/null 2>"$temp/error" &
pid=$!
trap 'kill -TERM "$pid" 2>/dev/null || true' HUP INT TERM
status=0
wait "$pid" || status=$?
trap - HUP INT TERM
if [ -s "$KO_EXIT_CODE" ]; then
    status=$(cat "$KO_EXIT_CODE")
elif [ "$status" = 0 ]; then
    status=1
fi
if [ "$status" != 0 ]; then
    # Record a diagnostic category without persisting URLs, book titles or credentials.
    if grep -q 'unrecognized PocketBook model' "$temp/error"; then
        echo "Unrecognized PocketBook model" >> "$log"
    else
        echo "Runtime failed ($status)" >> "$log"
    fi
fi
exit "$status"
