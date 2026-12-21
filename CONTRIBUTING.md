# Uplink's docs

The source of Uplink's user and developer docs, served at https://uplinkmessenger.com/docs/, and of the book
"Uplink: The Complete Guide", at https://uplinkmessenger.com/docs/the_book/ (with an EPUB for Kindle beside it).

- `pages.mjs`: every page, its section, icon, title and summary, in the order the sidebar shows them.
- `pages/*.html`: the pages. Besides plain HTML they use the docs' own tags, which draw the app's screens in its own
  look: `<m-screen>`, `<m-section>`, `<m-row>`, `<m-btn>`, `<m-convo>`, `<m-bubble>`, `<m-menu>`, `<steps>`,
  `<note>`, `<ui>` and others, and icons by the app's names (Lucide's names, drawn from Phosphor's duotone set).
- `api/app-methods.json`: the plugin API reference, written by the app from its own registry.
- `sdk/`: the Uplink SDK's examples, one file per example in each language (`ts`, `rust`, `go`, `dart`), shown on
  the SDK pages by `<sdk-code file="…" region="…"/>`. `node sdk/check.mjs <uplink-sdk checkout>` builds every one
  against the libraries, so what a page shows compiles: run it after changing either.
- `widget.css`, `widget.js` enhance the [website chat guide](https://uplinkmessenger.com/docs/sdk/web/).
  The build expands `<widget-script/>` and `<widget-script framework="next"/>` from the verified widget release.
  Use [the rendered Markdown](https://uplinkmessenger.com/docs/sdk/web.md) for complete code examples.
- `docs.css`, `docs.js`: the docs' look and their search, contents, theme switch and the SDK's language switch.
- `book/`: the book's chapters (Markdown, with the same tags in `<figure>` blocks), the reader's CSS and script, and
  the EPUB's CSS.

## Building

## Build locally

Use a fresh [Uplink checkout](https://github.com/UplinkMessenger/Uplink). Its docs build also reads app icons, design tokens and example plugins. To preview your changes, use this repository as `docs-src/` in that checkout. The [CI workflow](.github/workflows/ci.yml) shows how to point a temporary checkout at your working copy.

```sh
node tool/build-docs.mjs
node tool/build-docs.mjs --check
node tool/build-book.mjs --no-epub
node tool/build-book.mjs --book tech --no-epub
```

Open `site/docs/` through a local web server. Run the book builds without `--no-epub` for EPUB output.
