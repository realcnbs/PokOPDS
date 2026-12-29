# PokOPDS porting plan

Investigated 2026-12-20. The Era PB700 is the first test device. Target current and recent readers running Linux-based PocketBook OS, including color and button-only models. The first hardware test passed on the monochrome Era.

**Minimum useful experience on every target** — launch independently, add a catalog, browse and search OPDS 1 and 2, save a book to a visible folder, open it with the user's reader and exit cleanly. Preserve bookmarks, authentication, covers, language filters and batch downloads. A missing library refresh or Wi-Fi control must leave the rest usable.

## Release status

Version `0.1.0` hides the runtime from Library scans using a [dot-prefixed folder](https://github.com/koreader/koreader/issues/9030). It includes both ARM runtimes, an isolated launcher, a timed prompt for slow catalog and search requests, D-pad focus and a best-effort InkView `BookReady` notification. See [installation and rollback](README.md).

On the Era, USB inspection confirmed that an EPUB and two FB2 archives were saved but absent from the Library index after `BookReady`. Starting with `0.1.1`, completed downloads also request one firmware scan on exit. The launcher defers if the scanner is busy and waits up to two minutes for its own scanner to report completion. It never edits the Library database. Indexing on the Era still needs an on-device check.

The model test exercises 27 identifier strings, including aliases, with a simulated InkView model response. Package and emulator tests cover runtime selection, HTTPS, OPDS feeds, navigation, download cancellation, process cleanup and seven screen sizes. The live catalog check reached Project Gutenberg, Standard Ebooks, textos.info and Gallica. Internet Archive timed out. The configured ManyBooks URL used HTTP and was rejected.

| Device | Firmware | Result on 2026-12-20 |
| --- | --- | --- |
| PocketBook Era PB700 | U700.6.10.3209 | Installed and reported working with the hidden runtime. The release uses the same launcher and runtime files. |

A full per-feature checklist is still pending, including rotation, suspend, button mapping and library refresh across firmware versions.

## Coverage and distribution

Version `0.2.0` adds download progress, external cover approval, book validation and signed app updates. The launcher selects `pocketbook` or `pocketbookhf` before the verifier checks the target and runtime fingerprint. Only the five listed Lua application modules can be updated. The verifier, launcher, native libraries and public key stay in the USB installation. The reader keeps the previous app until the new UI has run for two seconds.

On hardware, test both a successful restart and recovery after an interrupted trial. Verify that catalog settings, bookmarks, download paths and pending Library scans survive the restart. Verify downloaded EPUB and zipped FB2 files in Library after exit.

Ship one PocketBook OS ZIP containing the Lua application and both Linux runtime variants. Treat all PocketBook OS 6.x releases and newer as targets. Keep late 5.x devices eligible where the runtime and hardware allow it. Test by capability and record exact firmware results. Do not block a working reader just because its firmware patch version is new.

| Family | Planned route | First checks |
| --- | --- | --- |
| Era PB700, Era Color, Era Lite | Standard Linux runtime | Start with PB700 at 1264 × 1680. Check inverted grip, keys, resume and touch. Test color separately. |
| Verse Lite, Verse, Verse Pro, Verse Pro Color, Basic Lux 4, Touch Lux 4/5, Touch HD 3, Color | Standard Linux runtime | Small screens, keyboard, memory use, grayscale and color covers |
| InkPad 3/Pro, 4, Lite, X, Color 1/2/3 | Standard Linux runtime | Large screens, rotation, batch downloads and library indexing |
| Basic Lux 3 and other network-capable key-only readers | Standard Linux runtime plus keyboard navigation | Complete setup, text input, search, download and exit without touch |
| Verta PB635, Verta Color PB635K3, InkPad One PB1030 | Hard-float Linux runtime | Boot, display, input and library checks on this hardware family |
| [PocketBook Q](https://pocketbook.ch/en-ch/catalog/e-readers/pocketbook-q-ch) | Experimental hard-float PB5084 profile | Verify the [community-reported ID](https://www.reddit.com/r/pocketbook/comments/1yj00wa/its_finally_here_pocketbook_q/), loader and tall 788 × 1576 layout on hardware. |

This table lists targets. Only the Era combination above has a hardware report. Include regional variants by observed device ID. Maintain a model list from the [PocketBook catalog](https://pocketbook.ch/en-ch/catalog) and [upstream device definitions](https://github.com/koreader/koreader/blob/abc1062bdfcee02b4faca73c91e1330d6ebc5b4e/frontend/device/pocketbook/device.lua). The driver rejects unrecognized models. For a missing ID, verify the closest profile on that device before adding it. Never guess framebuffer parameters.

## Evidence and build inputs

- Start from [BokOPDS v0.5.11](https://github.com/realcnbs/BokOPDS/tree/2c1784143ff535457ec0288247ebfe581c6e44a0). Its desktop suite passed in an isolated checkout. Additional UI self-tests passed at 600 × 800, 788 × 1576, 1072 × 1448, 1264 × 1680, 1404 × 1872 and 1680 × 1264. These exercise desktop Lua behavior. They do not check physical input, clipping, e-ink refresh or power use.
- The [v2026.07.1 PocketBook ZIP](https://github.com/koreader/koreader/releases/tag/v2026.07.1) passed checksum and ZIP integrity checks. Every Lua file common to that ZIP and the pinned Kobo ZIP matched byte for byte. Use this pair as a regression baseline. The older PocketBook package misses newer devices.
- Both [upstream nightly](https://github.com/koreader/koreader/releases/tag/ota) archives from 2026-12-19, version `v2026.07.2-432-gabc1062`, passed SHA-256 checks. Both contain the OPDS parser, autosuspend plugin, file manager utility, InkView support, TLS modules and CA bundle. Their ARM executables require different loaders. Use this matched pair for prototype evaluation and run the full suite against matching desktop sources. Preserve verified artifacts and corresponding sources before relying on rotating nightly URLs. Prefer a tested stable pair when available.

| Inspected archive | SHA-256 |
| --- | --- |
| koreader-pocketbook-v2026.07.1.zip | `e8c97dde98678df163913233f4582bb9ae2c5876f246c397a966dde15a482fcb` |
| koreader-pocketbook-v2026.07.2-432-gabc1062_2026-12-19.tar.xz | `cbe2a4bf9f1c06a5ad983f954d9773a8aacb89619be8c5da03582d25764e5f16` |
| koreader-pocketbookhf-v2026.07.2-432-gabc1062_2026-12-19.tar.xz | `212d772c3ebd26432a0b570adfbd79e80bf9623284862cbceb38ee5bdfd1b423` |

## Implementation and hardware checklist

### 1. Prove launch and one download on the Era

1. Keep PokOPDS independently buildable. Import the pinned BokOPDS overlay, assets, emulator scripts, fixtures, tests and notices into this project with source revision recorded. Keep internal module names initially. Change visible branding, demo paths and app identity. Use the same Lua sources for both runtimes. Exclude NickelHook, Qt, Kobo firmware profiles, Kobo installers and local build or user data.
2. Use `scripts/assemble-reader-shell.sh` to stage the PocketBook runtime from `applications/koreader/`. Preserve the parser and service dependencies before trimming. Include a PokOPDS entry point and omit the Kobo-only Wi-Fi shim, Kobo shell commands, reader UI, OTA updater and unrelated server tools.
3. Install via USB with `applications/PokOPDS.app` and `applications/.pokopds/`. Test discovery under Apps and check that Library skips the runtime files. Check whether a namespaced `system/bin` forwarding script is needed on any firmware. Leave KOReader, extension associations, stock apps and system libraries untouched. See the [installation guide](https://github.com/koreader/koreader/wiki/Installation-on-PocketBook-devices).
4. Write a minimal launcher using the [upstream launcher](https://github.com/koreader/koreader/blob/abc1062bdfcee02b4faca73c91e1330d6ebc5b4e/platform/pocketbook/koreader.app) as reference. Set working directory, runtime library path, CA file, isolated `KO_HOME`, lock and `KO_EXIT_CODE`. Leave `KO_PATH_OPEN_BOOK` unset. Keep worker cleanup limited to our own processes. Avoid root, device permission changes, global process kills and executable-stack overrides by default.
5. Use `/mnt/ext1/Books/PokOPDS` for downloads with `/mnt/ext1/Books` as the initial allowed root. Keep settings outside replaceable runtime files. Check free space, Unicode, duplicates, path containment and cancellation. Never accept executable extensions such as `.app` from a feed. Keep HTTPS validation, redirect credential isolation and atomic completion. Warn that saved credentials on USB-visible storage are readable.

**First device checkpoint** — record PB700 firmware, start twice, browse a controlled HTTPS catalog, download one EPUB, exit, locate and open it with the stock reader, relaunch and verify settings. Record whether the library discovers it automatically. Repeat with KOReader already installed.

### 2. Make Linux coverage broad

- Bundle both runtime variants in isolated directories. Select using the installed loader and compatible InkView libraries. Standard uses `/lib/ld-linux.so.3` and hard-float uses `/lib/ld-linux-armhf.so.3`. Test both, neither and ambiguous detection with fixtures. Use a minimal startup check before touching user state. Report an unsupported combination clearly. CPU marketing names and firmware numbers alone are insufficient.
- In `shell.lua`, use the existing action targets, `activate`, `back` and swipe behavior for page keys, visible focus, D-pad, OK and text entry. Use actual screen bounds after rotation or resume. Check touch, button-only operation, covers, fonts and keyboard visibility. Verify [PB700 button inversion reports](https://github.com/koreader/koreader/issues/15157) before applying any device-specific workaround.
- Use InkView through the runtime for networking and lifecycle. Allow system Wi-Fi setup and retry. Test offline launch, interrupted download, suspend, USB, foreground return, forced exit and low memory. Check [6.11 firmware startup issues](https://github.com/koreader/koreader/issues/15720) on affected hardware.
- Replace `Shell:markLibraryRefresh` in single, cancellation-after-completion and batch paths. Remove the Kobo pending file and “Finish & update library” promise. Show the saved path. First measure native discovery. Where needed, verify a supported notification or one bounded stock scanner pass per changed batch or exit. [Other implementations](https://github.com/N-Combinator/inkshelf/blob/4436508e156a6aeea88582c3448c76d2c700a344/src/library_scan.c) report different results across firmware. Never edit the library database, kill an existing scanner or mark a saved book failed when indexing fails.

### 3. Verify and ship by tested family

- Run the inherited suite on the selected runtime. Add tests for launcher selection, package paths, file safety, scan failures and key-only navigation. Inspect portrait, landscape, tall and color layouts beyond checking dimensions.
- Start physical tests with the Era, then cover a small Verse, a color reader, a large InkPad, a hard-float model, the Q and a key-only reader. Cover 6.8, 6.10, 6.11 and other available firmware branches. Track model, firmware, build, test date and results per feature. Do not collect serials or catalog secrets.
- Publish separate evidence for device-tested, community-tested, untested and known-limited combinations. A working launch alone does not verify library integration. Retest failed features after firmware upgrades.
- Verify clean install, upgrade, rollback and uninstall with books retained. Ship checksums, corresponding sources, dependency notices, install instructions and compatibility results. Keep the release job separate from Kobo. Keep the landing page linked to the latest release.
