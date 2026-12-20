#!/bin/sh
set -eu

project_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
runtime_dir="${project_dir}/build/reader-shell-emulator"
profile_dir="${POKOPDS_EMULATOR_PROFILE:-${project_dir}/build/reader-shell-profile}"

if [ ! -x "${runtime_dir}/pokopds.lua" ] || [ "${POKOPDS_REASSEMBLE:-0}" = "1" ]; then
    "${project_dir}/scripts/assemble-reader-shell.sh" "${runtime_dir}"
fi

mkdir -p "${profile_dir}"
if [ ! -f "${profile_dir}/settings.reader.lua" ]; then
    cp "${project_dir}/reader-shell/emulator/settings.reader.lua" \
        "${profile_dir}/settings.reader.lua"
fi

export POKOPDS_SHELL=1
export KO_HOME="${profile_dir}"
export SDL_VIDEO_X11_WMCLASS=PokOPDS
export SDL_VIDEO_WAYLAND_WMCLASS=PokOPDS
if [ -n "${POKOPDS_VIDEO_DRIVER:-}" ]; then
    export SDL_VIDEODRIVER="${POKOPDS_VIDEO_DRIVER}"
fi

cd "${runtime_dir}"
exec ./pokopds.lua "$@"
