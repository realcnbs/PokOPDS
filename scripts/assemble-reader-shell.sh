#!/bin/sh
set -eu

project_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
. "${project_dir}/reader-shell/runtime.lock"

cache_dir="${project_dir}/build/runtime-cache"
output_dir="${1:-${project_dir}/build/reader-shell-emulator}"
target=${2:-linux-x86_64}
prefix=applications/koreader
case "$target" in
    linux-x86_64) digest=$RUNTIME_DESKTOP_SHA256; prefix=lib/koreader ;;
    pocketbook) digest=$RUNTIME_PB_SHA256 ;;
    pocketbookhf) digest=$RUNTIME_HF_SHA256 ;;
    *) echo "Unknown target $target" >&2; exit 1 ;;
esac
name="koreader-$target-$RUNTIME_VERSION.tar.xz"
archive="$cache_dir/$name"
mkdir -p "${project_dir}/build"
work_dir=$(mktemp -d "${project_dir}/build/.reader-shell.XXXXXX")

cleanup() {
    rm -rf -- "${work_dir}"
}
trap cleanup EXIT HUP INT TERM

mkdir -p "${cache_dir}"
. "$project_dir/scripts/fetch.sh"
fetch "$archive" "https://github.com/koreader/koreader/releases/download/ota/$name" "$digest"
mkdir -p "${work_dir}/unpacked" "${work_dir}/runtime"
tar -xJf "${archive}" -C "${work_dir}/unpacked"
cp -a "${work_dir}/unpacked/$prefix/." "${work_dir}/runtime/"
cp -a "${project_dir}/reader-shell/overlay/." "${work_dir}/runtime/"
patch --fuzz=0 "$work_dir/runtime/common/ssl.lua" < "$project_dir/reader-shell/luasec-ip.patch"
if [ "$target" = pocketbookhf ]; then
    patch --fuzz=0 "$work_dir/runtime/frontend/device/pocketbook/device.lua" < "$project_dir/reader-shell/pocketbook-q.patch"
fi
for entry in ota common/lj-wpaclient dbclient dropbear scp sftp-server unpack fbdepth fbink; do
    rm -rf -- "$work_dir/runtime/$entry"
done

# Keep the mature parser beside the PokOPDS shell, then remove unrelated apps.
cp "${work_dir}/runtime/plugins/opds.koplugin/opdsparser.lua" \
    "${work_dir}/runtime/frontend/apps/pokopds/opdsparser.lua"
cp -a "${work_dir}/runtime/plugins/autosuspend.koplugin" \
    "${work_dir}/autosuspend.koplugin"
mkdir -p "${work_dir}/service-support/apps/filemanager"
cp "${work_dir}/runtime/frontend/apps/filemanager/filemanagerutil.lua" \
    "${work_dir}/service-support/apps/filemanager/filemanagerutil.lua"
rm -rf -- \
    "${work_dir}/runtime/frontend/apps/cloudstorage" \
    "${work_dir}/runtime/frontend/apps/filemanager" \
    "${work_dir}/runtime/frontend/apps/reader" \
    "${work_dir}/runtime/plugins" \
    "${work_dir}/runtime/data/hyph" \
    "${work_dir}/runtime/l10n" \
    "${work_dir}/runtime/resources/quickstart" \
    "${work_dir}/runtime/sdcv" \
    "${work_dir}/runtime/tools" \
    "${work_dir}/runtime/reader.lua" \
    "${work_dir}/runtime/koreader.sh" \
    "${work_dir}/runtime/update_once.marker"
mkdir -p "${work_dir}/runtime/plugins"
mv "${work_dir}/autosuspend.koplugin" "${work_dir}/runtime/plugins/"
mkdir -p "${work_dir}/runtime/frontend/apps/filemanager"
mv "${work_dir}/service-support/apps/filemanager/filemanagerutil.lua" \
    "${work_dir}/runtime/frontend/apps/filemanager/filemanagerutil.lua"
python3 "$project_dir/scripts/build-app-update.py" --base-id > "$work_dir/runtime/APP_BASE"
cp "$project_dir/VERSION" "$work_dir/runtime/VERSION"
chmod +x "${work_dir}/runtime/pokopds.lua"

if [ "$output_dir" = "$project_dir/build/reader-shell-emulator" ]; then
    rm -rf -- "$output_dir"
elif [ -e "$output_dir" ]; then
    echo "Refusing to replace $output_dir" >&2
    exit 1
fi
mkdir -p "$(dirname -- "${output_dir}")"
mv -- "${work_dir}/runtime" "${output_dir}"

printf '%s\n' "Assembled ${RUNTIME_VERSION} $target shell at ${output_dir}"
