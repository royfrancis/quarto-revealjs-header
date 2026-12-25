# quarto-revealjs-header [![deploy](https://github.com/royfrancis/quarto-revealjs-header/actions/workflows/main.yml/badge.svg)](https://github.com/royfrancis/quarto-revealjs-header/actions/workflows/main.yml)

A Quarto extension to add header logos to RevealJS presentations

![](preview.webp)

## Features

- Logo at the top left, top right or both, on every slide
- Optional link on each logo, to a URL or another page of the project
- Adjustable height for each logo
- Alt text for each logo
- Logos that scale with the slides on large and small screens
- Works together with the default RevealJS logo at the bottom

## Install

- Requires Quarto >= 1.2.0
- In the root of the Quarto project, run in the terminal:

```bash
quarto add royfrancis/quarto-revealjs-header
```

This installs the extension in the `_extensions` folder.

## Usage

Add the filter and the logos to the YAML metadata of the presentation:

```yaml
filters:
  - revealjs-header
format:
  revealjs:
    header-logo-left: quarto.png
    header-logo-left-url: https://quarto.org
    header-logo-right: reveal.svg
```

For more examples, see the [documentation](https://royfrancis.github.io/quarto-revealjs-header/usage.html) and the [demo presentation](https://royfrancis.github.io/quarto-revealjs-header/tests/demo/).

## Options

Options are set under `format: revealjs`.

| Option | Default | Description |
|---|---|---|
| `header-logo-left` | none | Path or URL of the left logo |
| `header-logo-right` | none | Path or URL of the right logo |
| `header-logo-left-url` | none | Link for the left logo. A URL, or a path relative to the `.qmd` file, such as `../index.qmd` |
| `header-logo-right-url` | none | Link for the right logo. A URL, or a path relative to the `.qmd` file, such as `../index.qmd` |
| `header-logo-left-height` | `2.2rem` | Height of the left logo as a CSS length |
| `header-logo-right-height` | `2.2rem` | Height of the right logo as a CSS length |
| `header-logo-left-alt` | `Logo` | Alt text of the left logo |
| `header-logo-right-alt` | `Logo` | Alt text of the right logo |

The height applies at the normal size of the slides. The logos grow on large screens and shrink on small ones, together with the slide content.

Example with all options:

```yaml
filters:
  - revealjs-header
format:
  revealjs:
    header-logo-left: quarto.png
    header-logo-left-url: https://quarto.org
    header-logo-left-height: 2em
    header-logo-left-alt: Quarto
    header-logo-right: reveal.svg
    header-logo-right-url: ../index.qmd
    header-logo-right-height: 50px
    header-logo-right-alt: RevealJS
```

## Limitations

- Only RevealJS is supported. Other formats are left unchanged.
- The logos are the same on all slides.
- Logos much taller than the default can cover the slide titles.

## Acknowledgements

- [shafayetShafee/reveal-header](https://github.com/shafayetShafee/reveal-header), which this extension is based on
- [Quarto](https://quarto.org/) for the publishing framework

---

2027 • Roy Francis
