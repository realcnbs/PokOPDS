"""Inspect ZIP paths, native loaders and both self-contained application trees."""
from pathlib import PurePosixPath
import stat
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
        assert not name.endswith((".part", ".orig", ".rej")), name
    launcher = "applications/PokOPDS.app"
    assert archive.getinfo(launcher).external_attr >> 16 & 0o111
    assert archive.read(launcher).startswith(b"#!/bin/sh\n")
    for notice in ("LICENSE", "THIRD_PARTY.md"):
        assert archive.getinfo("applications/.pokopds/" + notice).file_size > 0
    for target, loader in [("pocketbook", b"/lib/ld-linux.so.3"), ("pocketbookhf", b"/lib/ld-linux-armhf.so.3")]:
        prefix = f"applications/.pokopds/{target}/"
        binary = archive.read(prefix + "luajit")
        assert archive.getinfo(prefix + "luajit").external_attr >> 16 & 0o111
        assert binary.startswith(b"\x7fELF\x01\x01") and binary[18:20] == b"\x28\x00" and loader in binary
        for filename in ("pokopds.lua", "data/ca-bundle.crt", "libs/libinkview-compat.so",
                         "common/ssl.so", "ffi/inkview.lua", "plugins/autosuspend.koplugin/main.lua",
                         "frontend/apps/pokopds/opdsparser.lua", "frontend/apps/pokopds/main.lua",
                         "frontend/apps/pokopds/shell.lua", "frontend/apps/pokopds/secure_http.lua"):
            assert archive.getinfo(prefix + filename).file_size > 0, filename
        driver = archive.read(prefix + "frontend/device/pocketbook/device.lua")
        assert b'codename == "700"' in driver
        if target == "pocketbookhf":
            assert all(f'codename == "{code}"'.encode() in driver for code in ("635", "635K3", "1030", "5084"))
print("package-tests: ok")
