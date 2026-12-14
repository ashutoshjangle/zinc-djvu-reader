# DjVu Reader for Zinc

A [Zinc](https://github.com/ABorakati/zinc) plugin that opens DjVu files (`.djvu`, `.djv`) in Zinc's reader, like PDFs. With the plugin installed and switched on, a DjVu attachment opens in a reader tab with zoom, rotation, page colours, thumbnails, find, text selection and copy, highlights, underlines, notes, image and ink annotations, the outline (bookmarks), links inside the book and to the web, Reading View and Read Aloud. Text features use the file's text layer (for a scan, its OCR layer). Highlights and notes are kept in your Zinc library, as for a PDF; the DjVu file itself is never changed.

It is written in pure Rust and ships as one WebAssembly file, so the same plugin runs on Windows, macOS and Linux.

Decoding is done by [`djvu-rs`](https://crates.io/crates/djvu-rs) (MIT), a pure-Rust DjVu decoder written from the public DjVu v3 specification: IW44 wavelet images, JB2 text masks, colour layers, text layers, bookmarks, links and metadata. Single pages and bundled documents open; an indirect document (one book split over many files) does not, because Zinc hands the plugin one file, and the reader says so.

## Download and install

1. Download **`djvu-reader-0.1.0.znplugin`** from the [latest release](https://github.com/ashutoshjangle/zinc-djvu-reader/releases/latest).
2. In Zinc, open **Settings › Plugins**, click **Install Plugin…** and pick the file.
3. Make sure **DjVu Reader** is switched on. DjVu attachments now open in the reader.

The same file works on Windows, macOS and Linux. It needs no permissions. It needs a Zinc version with document-format support, which is not in a Zinc release yet: see [Requirements](#requirements).

## Requirements

- **Zinc with document-format support.** The plugin targets the `plugin-format` world (the `document-format` interface): Zinc's desktop app needs that support to open other file types in its reader. It is not in a Zinc release yet (Zinc 0.4.15 and earlier lack it). Those versions accept the file but cannot open DjVu files with it: DjVu attachments keep opening in your default app.
- To build: Rust with the `wasm32-wasip2` target.

## Build

```bash
rustup target add wasm32-wasip2
cargo build --release --target wasm32-wasip2
```

That writes `target/wasm32-wasip2/release/zinc_djvu_reader.wasm` (about 670 KB).

## Package

```bash
scripts/package.sh
```

That builds the plugin and writes `dist/djvu-reader-<version>.znplugin`: a zip holding `manifest.json` (with the sha256 of `plugin.wasm` pinned, as Zinc's plugin tools do) and `plugin.wasm`. On Windows, run it from Git Bash or WSL, or zip `manifest.json` and the built `.wasm` (renamed `plugin.wasm`) yourself; Zinc also accepts `.zip` and a plain folder.

## Test

```bash
cargo test                                                     # the decoder glue, on the sample document
cargo run --example inspect -- tests/fixtures/sample.djvu 0    # page sizes, words, outline, links of page 0
cargo run --example make_sample                                # rewrites tests/fixtures/sample.djvu
```

`tests/fixtures/sample.djvu` (1.3 KB) is made by `make_sample`: three US Letter pages at 150 dpi with a text layer, an outline, a title and two links.

## How it works

Zinc reads the manifest's `document_format` block to decide which attachments are DjVu (file extension, MIME type, or the `AT&TFORM` bytes a DjVu file starts with), without running the plugin. For each open document it makes a fresh, sandboxed instance of this component, calls `open` with the file, and asks for pages, words, the outline and links as you read. The plugin needs no permissions.

| Part | Where in the code |
|---|---|
| `document-format.open`: page sizes in points, title | `src/lib.rs` `open_document`, `src/engine.rs` `Doc::open` |
| `render-page`: a page at the size Zinc draws it | `src/engine.rs` `Doc::render` |
| `page-words`: words with boxes and lines from the text layer | `src/engine.rs` `Doc::words` |
| `outline`, `page-links`: bookmarks and hyperlink areas | `src/engine.rs` `Doc::outline`, `Doc::links` |

`vendor/zinc-plugin-api/` is a copy of Zinc's Rust plugin SDK and interface files, so this repository builds on its own (see its README).

## License

Apache-2.0 (`LICENSE-APACHE`). `djvu-rs` is MIT. The vendored Zinc plugin API is from Zinc, which is Apache-2.0.
