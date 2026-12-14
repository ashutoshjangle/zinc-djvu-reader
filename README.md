# DjVu Reader for Zinc

A [Zinc](https://github.com/ABorakati/zinc) plugin that opens DjVu files (`.djvu`, `.djv`) in Zinc's reader, like PDFs. With the plugin installed and switched on, a DjVu attachment opens in a reader tab with zoom, rotation, page colours, thumbnails, find, text selection and copy, highlights, underlines, notes, image and ink annotations, the outline (bookmarks), links inside the book and to the web, Reading View and Read Aloud. Text features use the file's text layer (for a scan, its OCR layer). Highlights and notes are kept in your Zinc library, as for a PDF; the DjVu file itself is never changed.

It is written in pure Rust and ships as one WebAssembly file, so the same plugin runs on Windows, macOS and Linux.

Decoding is done by [`djvu-rs`](https://crates.io/crates/djvu-rs) (MIT), a pure-Rust DjVu decoder written from the public DjVu v3 specification: IW44 wavelet images, JB2 text masks, colour layers, text layers, bookmarks, links and metadata. Single pages and bundled documents open; an indirect document (one book split over many files) does not, because Zinc hands the plugin one file, and the reader says so.

## Requirements

- **Zinc with document-format support.** The plugin targets the `plugin-format` world (the `document-format` interface), which Zinc's desktop app needs in order to open other file types in its reader. That support is not in a Zinc release yet. Without it, Zinc refuses or ignores the plugin, and DjVu files keep opening in your default app.
- To build: Rust with the `wasm32-wasip2` target.

## Build

```bash
rustup target add wasm32-wasip2
cargo build --release --target wasm32-wasip2
```

That writes `target/wasm32-wasip2/release/zinc_djvu_reader.wasm` (about 670 KB).

## Install in Zinc

Zinc installs a folder or a `.zplugin` file (a zip) holding `manifest.json` and `plugin.wasm`:

```bash
mkdir -p dist
cp manifest.json dist/
cp target/wasm32-wasip2/release/zinc_djvu_reader.wasm dist/plugin.wasm
cd dist && zip ../djvu-reader-0.1.0.zplugin manifest.json plugin.wasm
```

On Windows (PowerShell), make the same `dist` folder and run `Compress-Archive dist\* djvu-reader-0.1.0.zip`; Zinc accepts `.zip` too.

Then in Zinc: **Settings › Plugins › Install Plugin…**, pick the `.zplugin` (or the `dist` folder), and make sure **DjVu Reader** is switched on.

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
