"""Validate real books and generated invalid inputs using the packaged Lua reader."""
import os
from pathlib import Path
import subprocess
import tempfile
from zipfile import ZIP_DEFLATED, ZipFile

BOOKS = Path(__file__).parent / "fixtures/books"
RUN = """
require("setupkoenv")
G_defaults = require("luadefaults"):open()
G_reader_settings = require("luasettings"):wrap({language="en"})
local validate = require("apps/pokopds/book_validation").validateFile
local path = os.getenv("BOOK")
local result = validate(path, ".epub", require("libs/libkoreader-lfs").attributes(path, "size"))
print(result.ok and "ok" or result.error)
"""


def check(path, expected="ok"):
    result = subprocess.run(["./luajit", "-e", RUN], check=True, capture_output=True, text=True,
                            env={**os.environ, "KO_HOME": folder, "BOOK": str(path)}, timeout=25)
    message = result.stdout.splitlines()[-1]
    assert message == "ok" if expected == "ok" else expected in message, (path, expected, message)


def validate(entries, expected="ok"):
    with ZipFile(source, "w", ZIP_DEFLATED) as book:
        for name, data in entries.items():
            book.writestr(name, data)
    check(source, expected)


with tempfile.TemporaryDirectory() as folder:
    for filename in ("pg11-images-3.epub", "pg1342-images.epub", "pg2701-images-3.epub", "sample.epub"):
        check(BOOKS / filename)
    source = Path(folder) / "in.epub"
    with ZipFile(BOOKS / "sample.epub") as sample:
        data = {name: sample.read(name) for name in sample.namelist()}
    OPF = "OEBPS/content.opf"
    chapter = "OEBPS/ch2.xhtml"
    source.write_bytes((BOOKS / "sample.epub").read_bytes()[:-22])
    check(source, "missing ZIP directory")
    validate({**data, "../outside": b"x"}, "unsafe path")
    validate({"index.html": b"<html/>"}, "mimetype")
    validate({k: v for k, v in data.items() if k != OPF}, "missing EPUB file")
    validate({k: v for k, v in data.items() if k != chapter}, "missing EPUB file")
    validate({**data, OPF: data[OPF].replace(b'idref="ch1"', b'idref="unknown"')}, "unknown spine")
    validate({**data, chapter: b"<html><body></html>"}, "mismatched")
    for markup in (b"<script/>", b'<p onclick="">Test</p>', b"<iframe/>",
                   b'<a href="javascript:">Link</a>'):
        validate({**data, chapter: b"<html><body>" + markup + b"</body></html>"}, "unsupported active")
    validate({**data, "OEBPS/asset.svg": b"<svg><script/></svg>"}, "unsupported active")
    validate({**data, OPF: data[OPF].replace(b'id="ch1"', b'id="ch1" properties="scripted"')},
             "unsupported scripted")
    validate({**data, "OEBPS/extra.js": b""}, "unsupported scripted")
    for delta in (-1, 0, 1):
        validate({**data, "cover.jpg": bytes(8 * 1024**2 + delta)},
                 "oversized ZIP entry" if delta > 0 else "ok")
        entries = {str(i): b"" for i in range(4096 + delta - len(data))}
        validate({**data, **entries}, "ZIP directory too large" if delta > 0 else "ok")

print("book-validation-test: ok")
