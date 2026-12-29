"""Inspect ZIP paths, native loaders and both self-contained application trees."""
from pathlib import Path, PurePosixPath
import stat
import struct
import subprocess
import sys
from zipfile import ZipFile

if not __debug__:
    sys.exit("Package verification requires Python assertions. Disable -O and PYTHONOPTIMIZE.")

with ZipFile(sys.argv[1]) as archive:
    assert archive.testzip() is None
    seen = set()
    for entry in archive.infolist():
        name = entry.filename
        path = PurePosixPath(name)
        assert name.casefold() not in seen, name
        seen.add(name.casefold())
        assert not stat.S_ISLNK(entry.external_attr >> 16), name
        assert ".." not in path.parts and not path.is_absolute() and "\\" not in name
        assert name in ("applications/", "applications/PokOPDS.app") or name.startswith("applications/.pokopds/"), name
        assert path.name not in ("settings.reader.lua", "reader.lua", "launch.log", "dropbear",
                                 "scp", "sftp-server", "dbclient", "update_once.marker"), name
        assert not name.endswith((".part", ".orig", ".rej", ".pem", ".epub")), name
    launcher = "applications/PokOPDS.app"
    assert archive.getinfo(launcher).external_attr >> 16 & 0o111
    assert archive.read(launcher).startswith(b"#!/bin/sh\n")
    for notice in ("LICENSE", "THIRD_PARTY.md"):
        assert archive.getinfo("applications/.pokopds/" + notice).file_size > 0
    root = Path(__file__).resolve().parents[1]
    for icon in ("desktop_app_pokopds.bmp", "desktop_app_pokopds_f.bmp"):
        bmp = archive.read("applications/.pokopds/" + icon)
        assert bmp == (root / "assets" / icon).read_bytes()
        assert bmp[:2] == b"BM" and struct.unpack_from("<iiHHI", bmp, 18) == (100, 100, 1, 8, 0)
    base = subprocess.check_output([sys.executable, root / "scripts/build-app-update.py", "--base-id"])
    public_key = (root / "reader-shell/overlay/app-update.pub").read_bytes()
    assert len(bytes.fromhex(public_key.decode())) == 32
    for target, loader in [("pocketbook", b"/lib/ld-linux.so.3"), ("pocketbookhf", b"/lib/ld-linux-armhf.so.3")]:
        prefix = f"applications/.pokopds/{target}/"
        assert archive.read(prefix + "APP_BASE") == base
        assert archive.read(prefix + "VERSION") == archive.read("applications/.pokopds/VERSION")
        assert archive.read(prefix + "app-update.pub") == public_key
        binary = archive.read(prefix + "luajit")
        assert archive.getinfo(prefix + "luajit").external_attr >> 16 & 0o111
        assert binary.startswith(b"\x7fELF\x01\x01") and binary[18:20] == b"\x28\x00" and loader in binary
        for filename in ("pokopds.lua", "data/ca-bundle.crt", "libs/libinkview-compat.so",
                         "common/ssl.so", "ffi/inkview.lua", "plugins/autosuspend.koplugin/main.lua",
                         "frontend/apps/pokopds/opdsparser.lua", "frontend/apps/pokopds/main.lua",
                         "frontend/apps/pokopds/shell.lua", "frontend/apps/pokopds/secure_http.lua",
                         "frontend/apps/pokopds/book_validation.lua", "frontend/apps/pokopds/download_space.lua",
                         "frontend/pokopds_update.lua", "libs/libcrypto.so.57", "libs/libarchive.so.13"):
            assert archive.getinfo(prefix + filename).file_size > 0, filename
        driver = archive.read(prefix + "frontend/device/pocketbook/device.lua")
        assert b'codename == "700"' in driver
        if target == "pocketbookhf":
            assert all(f'codename == "{code}"'.encode() in driver for code in ("635", "635K3", "1030", "5084"))
print("package-tests: ok")
