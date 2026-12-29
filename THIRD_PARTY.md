# Source and notices

PokOPDS derives from [BokOPDS v0.5.11](https://github.com/realcnbs/BokOPDS/tree/2c1784143ff535457ec0288247ebfe581c6e44a0) under AGPL-3.0-or-later. This adaptation changes packaging, launch, input, downloads and library integration for PocketBook OS.

The updater, validation and progress changes adapt [BokOPDS through 095fac7](https://github.com/realcnbs/BokOPDS/tree/095fac7014a60da0d6d119e17eb847b41c94df36). The source-only test suite includes Project Gutenberg editions of [Alice’s Adventures in Wonderland](https://www.gutenberg.org/ebooks/11), [Pride and Prejudice](https://www.gutenberg.org/ebooks/1342) and [Moby Dick](https://www.gutenberg.org/ebooks/2701) with the original notices.

- [KOReader](https://github.com/koreader/koreader/tree/abc1062bdfcee02b4faca73c91e1330d6ebc5b4e) and [koreader-base](https://github.com/koreader/koreader-base/tree/7500d3034f3c248cd9adf21fdf3bc969c507d211) provide the reader runtime, drivers, UI widgets, native libraries and OPDS parser. See the runtime COPYING files and component licenses.
- The bundled Mozilla certificate data is distributed under MPL-2.0.
- The Lucide 0.577.0 and Feather-derived icons retain their ISC and MIT notices in the lucide directory.
- The LuaSec change checks IP subject alternative names. The experimental Q profile follows [community experience with PB5084](https://www.reddit.com/r/pocketbook/comments/1yj00wa/its_finally_here_pocketbook_q/). Both patches are in reader-shell.

## Rebuilding the release

The release source archive includes the PokOPDS code and build scripts, both upstream source archives, the [crengine](https://github.com/koreader/crengine/tree/5c7c6e026938a4bc87d0b54bceeee47363e75bbe) and [font](https://github.com/koreader/koreader-fonts/tree/046976988aa33639d60d6ffd25c7a0ff50b72ac0) submodule archives, and the three pinned runtime builds used for packaging and testing. See [runtime.lock](reader-shell/runtime.lock) for revisions and hashes. Only the two PocketBook runtimes are installed.

To build upstream from source, check out the KOReader revision above with its submodules and follow its [build instructions](https://github.com/koreader/koreader/blob/abc1062bdfcee02b4faca73c91e1330d6ebc5b4e/README.md). Additional native dependency source URLs, checksums, patches and build instructions are in the [koreader-base third-party recipes](https://github.com/koreader/koreader-base/tree/7500d3034f3c248cd9adf21fdf3bc969c507d211/thirdparty) included in the source archive. These dependencies are fetched separately when compiling upstream.

The website adapts the BokOPDS landing page and uses Noto Sans under the SIL Open Font License 1.1. See [the font notice](https://github.com/realcnbs/PokOPDS/blob/main/docs/fonts/OFL.txt).
