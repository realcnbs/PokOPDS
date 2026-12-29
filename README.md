# <img src="assets/menu-book-active.svg" width="36" height="36" alt=""> PokOPDS

**A better way to browse OPDS catalogs on your PocketBook.** If the built-in app feels clunky, PokOPDS lets you jump straight to a favorite author, search across a catalog and download several books at once. Keep reading in the PocketBook app you already use.

[Download the latest release](https://github.com/realcnbs/PokOPDS/releases/latest) · [Screenshots and installation](https://pokopds.com/) · [Report a problem](https://github.com/realcnbs/PokOPDS/issues)

**Using a Kobo?** [BokOPDS](https://github.com/realcnbs/BokOPDS) lets you browse catalogs and download books from your Kobo home screen.

- Browse OPDS 1 and 2 catalogs, filter by language and bookmark any catalog page.
- Read descriptions, choose a format and select books across pages.
- Save books directly to your library. No separate KOReader installation is required.

**Tested on PocketBook Era PB700 with firmware 6.10.3209.** The single ZIP includes standard and hard-float ARM runtimes for Linux-based PocketBook OS. Other models are unverified and the PocketBook Q profile is experimental. Android is unsupported. See [model coverage](PORTING.md#coverage-and-distribution).

## Install and try it

1. Back up your books and settings. Check the ZIP against the matching SHA256SUMS on your computer.
2. Connect over USB. Extract the ZIP on the computer, then merge its entire `applications` directory into the reader's USB root. Keep all other apps. Enable **Show hidden files** to confirm both `applications/PokOPDS.app` and `applications/.pokopds/` were copied. The hidden folder keeps runtime files such as licenses out of Library scans. To show the **po** icon in **General** on an Era, follow the [optional launcher setup](#optional-launcher-icon) before ejecting.
3. Eject safely, connect to Wi-Fi in PocketBook settings, and open **Apps → User’s → PokOPDS** (or **General → PokOPDS** if you added the icon). If it fails to open, check `applications/.pokopds/launch.log` over USB.
4. Add an HTTPS catalog URL. Local catalogs work without public internet access if the reader can reach the server and verify its certificate. Enter the username and password in their separate fields. Saved credentials are readable by anyone with access to the reader's storage. Avoid reusing a sensitive password.
5. Browse, search or bookmark a page. Tap a title to download a format, or select multiple books. Use the page buttons to scroll. On directional controls, use arrows to move focus and OK to select. Press Return to close the keyboard after editing.
6. Exit PokOPDS after downloading. Open **Library → Folders → Books → PokOPDS** or your chosen folder inside Books. PokOPDS requests one firmware scan on exit for all new downloads. Give the Library time to refresh. If the folder still looks empty, check it over USB before downloading again. The launcher records the scan result in `applications/.pokopds/launch.log`.

If a catalog or search takes 15 seconds, PokOPDS asks whether to keep waiting. Choose **Wait longer** within 15 seconds to keep the same request running. The prompt returns after another 30 seconds. You can cancel at any time. Each request stops after three minutes at most.

## Optional launcher icon

PocketBook can show a generic icon and `@PokOPDS` under **User's**. The installer leaves your shared app layout alone. The steps below were tested on an Era PB700 running firmware 6.10.3209 with version 7 of `system/config/desktop/view.json`. Skip them if the file or layout differs, or if the icon already works.

1. Confirm that both `desktop_app_pokopds.bmp` and `desktop_app_pokopds_f.bmp` are in `applications/.pokopds/`. For the original 0.2.0 ZIP, copy them from [assets](assets/) first.
2. Back up `system/config/desktop/view.json` to your computer. Add this entry inside the existing `applications` object, keeping the other entries and separating them with commas.

   ```json
   "U_PokOPDS": {
     "path": "/mnt/ext1/applications/PokOPDS.app",
     "title": "PokOPDS",
     "icon": { "path": "applications/.pokopds/desktop_app_pokopds.bmp" },
     "focused_icon": { "path": "applications/.pokopds/desktop_app_pokopds_f.bmp" }
   }
   ```

3. In `view.groups`, add `"U_PokOPDS"` once to the `apps` list for `@General`. Save, safely eject and restart the reader if the menu has not refreshed.

To undo this or uninstall, remove the entry from both places. If the menu fails to load, restore the backup.

## Downloads

The progress screen shows bytes received and a percentage when the catalog provides a size. You can cancel a single download or the remaining queue. Books already saved stay on the reader.

PokOPDS checks EPUB, PDF, MOBI, FB2, HTML and TXT files before saving them to Books. It also accepts ZIPs containing a single matching FB2, HTML or TXT file. Unknown formats, damaged archives and detected active markup are rejected. These checks can reject interactive books and cannot establish that a book is safe. Use trusted catalogs.

Keep 64 MiB free for the reader in addition to your download. Archives have a 256 MiB limit on both downloaded and expanded size, with up to 4,096 entries and 8 MiB per entry. Single FB2 and HTML documents have an 8 MiB limit too.

When a book cover comes from a different server, PokOPDS asks before contacting it. Loading the cover shares your IP address and the cover request with that server. Approval applies to that request only.

## App updates

Install PokOPDS 0.2.1 over USB to get the new launcher icons. Open **Settings → App updates → Check for updates** to check GitHub. Optional daily checks run when you open the app with Wi-Fi connected. They are off by default. Installation always needs your approval.

PokOPDS verifies the signature and compatibility of an app update before restarting. If the update fails to start, open PokOPDS again to return to the previous working version. Changes to the runtime, launcher, icons or verification key require a USB installation.

![App update settings](docs/assets/screenshots/app-updates.webp)

## USB upgrades and removal

1. Exit PokOPDS, connect over USB and back up `system/config/pokopds/` to your computer.
2. **For a rollback only**, move `system/config/pokopds/app-updates/` off the reader if it exists. Otherwise a newer installed or pending update can override the older USB version. Leave the rest of the settings in place.
3. Move `applications/PokOPDS.app` and `applications/.pokopds/` to your computer, then [install the desired version](#install-and-try-it) and eject safely.

**Upgrading from alpha.1 or alpha.2?** Move the old visible `applications/pokopds/` folder to your computer first. Leaving it on the reader lets Library keep scanning it. Existing entries may remain until Library refreshes.

To uninstall, undo any [custom launcher entry](#optional-launcher-icon), then remove `applications/PokOPDS.app` and `applications/.pokopds/`. Remove `system/config/pokopds/` separately to erase settings, credentials and cache. Keep the Books directory.

## Build and test

Use Linux with a POSIX shell, curl, GNU tar, xz, patch, zip, Python 3, sha256sum, OpenSSL, Xvfb, xauth and ImageMagick 7. The emulator uses the x86-64 runtime and X11. Run from this directory.

```sh
./scripts/test-reader-shell-emulator.sh
./scripts/build-release.sh
(cd dist && sha256sum -c SHA256SUMS)
```

Use `./scripts/run-reader-shell-emulator.sh` for interactive testing. Set `POKOPDS_REASSEMBLE=1` after changing the overlay. The full suite assembles a fresh desktop runtime. The ZIP build runs simulated launcher tests and inspects both packaged executables and file trees. For an offline build, extract the release’s `PokOPDS-<version>-source.tar.gz` in an empty directory. It includes the verified build inputs in `build/runtime-cache/` because upstream rotates nightly builds. GitHub’s automatic source downloads omit that cache. The exact inputs are in [runtime.lock](reader-shell/runtime.lock).

The desktop suite cannot verify InkView, physical buttons, power management, native indexing or actual device compatibility. Record model, firmware, PokOPDS version and results for each device. Omit serial numbers, credentials and private catalog URLs.

## Continuous integration and releases

Every push to `main` triggers two TeamCity builds. **Verify main** runs the emulator and launcher tests. **Build release** runs the tests, checks both ARM runtimes and saves the installation ZIP, source archive and `SHA256SUMS` as TeamCity artifacts.

To publish a stable release, update `VERSION` to `X.Y.Z` and push the matching `vX.Y.Z` tag with the release commit. TeamCity publishes to GitHub only when the tag and the tip of `main` both point to the tested commit. If you add the tag later, rerun **Build release** on that commit. Personal builds skip publication. Existing releases and drafts are preserved.

For subsequent app-only releases, sign the bundle locally from the tested tag and attach it to the published release. Keep the private key backed up outside the repository and CI. Tests use a temporary key.

```sh
set -eu
tag="v$(cat VERSION)"
test -z "$(git status --porcelain)"
test "$(git rev-parse HEAD)" = "$(git rev-parse "$tag^{commit}")"
bundle=$(./scripts/build-app-update.py --key "$HOME/.config/pokopds/app-release.pem")
gh release upload "$tag" "$bundle" --repo realcnbs/PokOPDS
```

The bundle name includes the base runtime fingerprint. Keep that name intact. If the fingerprint changes, readers need the matching full USB package.

See [third-party notices](THIRD_PARTY.md) and [LICENSE](LICENSE).
