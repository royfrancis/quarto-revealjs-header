# revealjs-header extension

A Quarto extension for adding header logos to revealjs slides.

## Files

- `_extension.yml`: Extension manifest.
- `revealjs-header.lua`: Lua filter that reads metadata and injects the header structure.
- `revealjs-header.js`: Runtime script that mounts the header in the reveal container.
- `revealjs-header.css`: Header and logo styling.

## Metadata options

Set these under `logo-left` and `logo-right` in `format: revealjs:`.

| Key | Type | Description |
|---|---|---|
| `path` | string | Path/URL of the logo image. Without it, the logo is not shown. |
| `path-dark` | string | Optional path/URL of the image to show instead on slides with a dark background color. |
| `alt` | string | Optional alt text. Defaults to `Logo`. |
| `height` | string or number | Optional CSS height (for example `2em`, `50px`) at normal window size. Defaults to `2.2rem`. See scaling note below. |
| `url` | string | Optional clickable URL. Absolute URL or path relative to the `.qmd` file (a relative `.qmd` target, e.g. `../index.qmd`, resolves to `.html` in the rendered link). |
| `padding-top` | string or number | Optional CSS padding above the logo. Defaults to `5px`, or `0` on screens up to 600px wide. |
| `padding-left` | string or number | Optional CSS padding to the left of the logo. Only for `logo-left`. Defaults to `1vw`. |
| `padding-right` | string or number | Optional CSS padding to the right of the logo. Only for `logo-right`. Defaults to `1vw`. |

Numbers without a unit are read as pixels. A plain value, such as `logo-left: quarto.png`, is read as `path`.

## Slide attributes

| Attribute | Description |
|---|---|
| `header-logos=false` | Hides both logos on the slide. For the title slide, set `data-header-logos: "false"` under `title-slide-attributes`. |

## Design notes

- The Lua filter sanitizes metadata values and ignores empty strings.
- Without any logo, nothing is added to the presentation.
- With one logo, the empty container on the other side is still rendered to keep a stable two-column layout.
- The header ignores clicks except on linked logos. Logos without a link never block the slide.
- The JavaScript mount is idempotent and guarded so it does not duplicate headers.
- The Lua filter adds the header after the slides, not inside the last slide. There, it would
  be removed with a hidden slide and stop Quarto from stretching a single image. The CSS hides
  the header until it is mounted.
- Pandoc changes characters such as `--` in metadata to typographic ones. The Lua filter
  changes them back in paths, links and CSS lengths, unless a file has the changed name.
- Quarto does not resolve paths from the project root (`/`) in added HTML outside of websites,
  so the Lua filter makes them relative to the document.
- Logos scale with reveal.js's own zoom factor (`Reveal.getScale()`), published by the
  JS as `--qrh-scale` on `<html>` and read by the CSS `calc()` sizing rule, so they grow
  and shrink in proportion to slide content across screen sizes instead of staying a
  fixed pixel size. `height` (set as `--qrh-logo-height` inline via the
  Lua filter) is the base size at `--qrh-scale: 1`, not a fixed on-screen size.
- With `path-dark`, both images are rendered inside the same link, with the classes
  `qrh-logo-default` and `qrh-logo-dark`. The CSS shows one of them.
- The JavaScript sets the classes `qrh-on-dark` and `qrh-hidden` on the header to match the
  current slide. The first is based on the `has-dark-background` class that reveal.js sets
  on the slide from its background color, the second on `data-header-logos`. In the overview,
  neither is set.
- With the `logo` option of Quarto, the slide number moves to the top right. The JavaScript
  publishes the width of the right logo as `--qrh-logo-right-width`, and the CSS places the
  slide number next to the logo.
- The header lies above the slides. The size of the logos does not affect the slide content.
  Large logos grow from the top corners into the slide and can cover the content. The CSS
  adds a fixed space of `1em` above the slide content.
- In PDF export, each page gets its own copy of the header, matched to the slide on the page.
- Padding does not scale. It is set as `--qrh-logo-padding-top` and
  `--qrh-logo-padding-side` inline via the Lua filter.

