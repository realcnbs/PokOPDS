#!/bin/sh
set -eu
umask 077
base=/mnt/ext1/applications/.pokopds
log="$base/launch.log"
unset KO_PATH_OPEN_BOOK POKOPDS_ALLOW_INSECURE_LOOPBACK
export LC_ALL=en_US.UTF-8
export POKOPDS_LIBRARY_ROOT=/mnt/ext1/Books
export POKOPDS_DOWNLOAD_DIR="$POKOPDS_LIBRARY_ROOT/PokOPDS"
export POKOPDS_SCAN_REQUEST="$base/scan.pending"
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
export POKOPDS_COMPATIBILITY_TARGET="$target"
export SSL_CERT_FILE="$runtime/data/ca-bundle.crt"
[ -s "$SSL_CERT_FILE" ] || { echo "Missing certificate bundle" > "$log"; exit 1; }
temp=$(mktemp -d /tmp/pokopds.XXXXXX)
export KO_EXIT_CODE="$temp/exit"
trap 'rm -f "$KO_EXIT_CODE" "$temp/error" "$temp/scan"; rmdir "$temp"' EXIT
# InkView destructors may override the process exit status. Device:exit records it.
echo "Starting PokOPDS ($target)" > "$log"
# Only the UI can request one restart, after a verified update has been saved.
for attempt in first retry; do
    rm -f "$KO_EXIT_CODE"
    LD_LIBRARY_PATH="$runtime/libs${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" \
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
    [ "$status" = 85 ] || break
done
if [ "$status" != 0 ]; then
    # Record a diagnostic category without persisting URLs, book titles or credentials.
    if grep -q 'unrecognized PocketBook model' "$temp/error"; then
        echo "Unrecognized PocketBook model" >> "$log"
    else
        echo "Runtime failed ($status)" >> "$log"
    fi
fi

refresh_library() {
    scanner=/ebrmain/bin/scanner.app
    [ -x "$scanner" ] || scanner=/ebrmain/cramfs/bin/scanner.app
    [ -x "$scanner" ] || { echo "Library scanner unavailable"; return; }
    if pidof scanner.app >/dev/null 2>&1; then
        echo "Library scanner busy, retrying on next exit"
        return
    fi
    # Consume this session's request before starting so later downloads queue another pass.
    rm -f "$POKOPDS_SCAN_REQUEST" || return
    "$scanner" </dev/null >"$temp/scan" 2>&1 &
    scan_pid=$!
    trap 'kill -TERM "$scan_pid" 2>/dev/null || true; remaining=0' HUP INT TERM
    # Some scanners stay alive after reporting completion. Only stop our own child.
    remaining=120
    while kill -0 "$scan_pid" 2>/dev/null; do
        if grep -q 'Scan finished' "$temp/scan" || [ "$remaining" -eq 0 ]; then
            kill -TERM "$scan_pid" 2>/dev/null || break
            sleep 1
            kill -KILL "$scan_pid" 2>/dev/null || true
            break
        fi
        sleep 1
        remaining=$((remaining - 1))
    done
    wait "$scan_pid" 2>/dev/null || true
    trap - HUP INT TERM
    if grep -q 'Scan finished' "$temp/scan"; then
        echo "Library scan finished"
    else
        echo "Library scan unconfirmed"
    fi
}

if [ "$status" = 0 ] && [ -f "$POKOPDS_SCAN_REQUEST" ]; then
    refresh_library >>"$log" || true
fi
exit "$status"
