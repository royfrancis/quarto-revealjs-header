# quarto-revealjs-header [![deploy](https://github.com/royfrancis/quarto-revealjs-header/actions/workflows/main.yml/badge.svg)](https://github.com/royfrancis/quarto-revealjs-header/actions/workflows/main.yml)

A Quarto extension to add header logos to RevealJS presentations

![](preview.webp)

## Features

- Logo at the top left, top right or both, on every slide
- Optional link on each logo, to a URL or another page of the project
- Adjustable height and padding for each logo
- Alt text for each logo
- Optional second image for each logo on slides with a dark background
- Logos can be hidden on chosen slides
- Logos of any size, without moving the slide content
- Logos that scale with the slides on large and small screens
- Works together with the default RevealJS logo at the bottom
- Works in PDF export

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
    logo-left:
      path: quarto.png
      url: https://quarto.org
    logo-right:
      path: reveal.svg
```

For more examples, see the [documentation](https://royfrancis.github.io/quarto-revealjs-header/usage.html) and the [demo presentation](https://royfrancis.github.io/quarto-revealjs-header/tests/demo/).

## Options

Options are set under `logo-left` and `logo-right` in `format: revealjs`. A logo is shown only if `path` is set. To set only the path, use the short form `logo-left: quarto.png`.

| Option | Default | Description |
|---|---|---|
| `path` | none | Path or URL of the logo |
| `path-dark` | none | Path or URL of the image to show instead on slides with a dark background |
| `alt` | `Logo` | Alt text of the logo |
| `height` | `2.2rem` | Height of the logo |
| `url` | none | Link for the logo. A URL, or a path relative to the `.qmd` file, such as `../index.qmd` |
| `padding-top` | `5px` | Space above the logo. The default is `0` on screens up to 600px wide |
| `padding-left` | `1vw` | Space to the left of the logo. Only for `logo-left` |
| `padding-right` | `1vw` | Space to the right of the logo. Only for `logo-right` |

Height and padding are CSS lengths, such as `30px` or `2em`. Numbers without a unit are read as pixels.

The height applies at the normal size of the slides. The logos grow on large screens and shrink on small ones, together with the slide content. The padding does not scale with the slides.

Example with all options:

```yaml
filters:
  - revealjs-header
format:
  revealjs:
    logo-left:
      path: quarto.png
      path-dark: quarto-dark.png
      alt: Quarto
      height: 2em
      url: https://quarto.org
      padding-top: 5px
      padding-left: 6px
    logo-right:
      path: reveal.svg
      path-dark: reveal-dark.svg
      alt: RevealJS
      height: 50
      url: ../index.qmd
      padding-top: 5px
      padding-right: 6px
```

## Hide logos

Add `header-logos=false` to a slide to hide both logos on it:

```markdown
## Slide without logos {header-logos=false}
```

For the title slide, use `title-slide-attributes` in the YAML metadata:

```yaml
format:
  revealjs:
    title-slide-attributes:
      data-header-logos: "false"
```

## Limitations

- Only RevealJS is supported. Other formats are left unchanged.
- The image for dark backgrounds follows the background color of the slide, not background images or dark themes.
- Large logos can cover the slide content.

## Acknowledgements

- [shafayetShafee/reveal-header](https://github.com/shafayetShafee/reveal-header), which this extension is based on
- [Quarto](https://quarto.org/) for the publishing framework

---

2027 • Roy Francis
