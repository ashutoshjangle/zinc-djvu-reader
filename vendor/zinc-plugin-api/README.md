# Zinc plugin API (vendored)

A copy of two folders of [Zinc](https://github.com/ABorakati/zinc)'s `plugin-api/`, so this plugin builds on its own:

- `sdk/rust/`: the Rust SDK (`zinc-plugin`), with the `format` feature this plugin uses.
- `wit/`: the `zinc:plugin@0.1.0` interface files, including `format.wit` (the `document-format` interface and the `plugin-format` world).

Taken from the Zinc tree with document-format support (commit `c0ceec04`, "feat(reader): open DjVu files through a document-format plugin"), unchanged. Zinc is Apache-2.0 (Copyright (c) 2026 Aditya Borakati; see `../../LICENSE-APACHE`); the SDK crate itself declares `license = "MIT"` in its `Cargo.toml`.

To update, copy `plugin-api/sdk/rust` and `plugin-api/wit` from a newer Zinc into this folder, keeping the same layout (the SDK finds the interface files at `../../wit`).
