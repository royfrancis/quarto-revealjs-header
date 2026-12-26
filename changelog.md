---
title: Versions
format: html
toc: true
---

## v2.0.0

- 26-Dec-2026
- Breaking change: logo options are now grouped under `logo-left` and `logo-right`. The old options no longer work and need to be renamed:

| Old option | New option |
|---|---|
| `header-logo-left`, `header-logo-right` | `path` |
| `header-logo-left-alt`, `header-logo-right-alt` | `alt` |
| `header-logo-left-height`, `header-logo-right-height` | `height` |
| `header-logo-left-url`, `header-logo-right-url` | `url` |

- Added `padding-top`, `padding-left` and `padding-right` for the space around the logos
- Heights without a unit are now read as pixels
- Added `path-dark` for a second image on slides with a dark background
- Added `header-logos=false` to hide the logos on a slide
- Added a short form to set only the path of a logo, such as `logo-left: quarto.png`
- Large logos now keep their proportions and don't move each other
- Fixed content at the bottom of slides being placed slightly too low
- Fixed missing space between logos and slide titles in PDF export
- Fixed missing logos in presentations where the last slide is hidden
- Fixed the size of a single image on the last slide, which was not stretched to fill the slide
- Fixed the slide number on top of the right logo when the default RevealJS logo is used
- Fixed `--` in paths, links and heights, which was changed to a dash
- Fixed logos shown twice on the last slide after rotating a phone or widening a narrow window

## v1.1.0

- 23-Dec-2026
- Added `header-logo-left-alt` and `header-logo-right-alt` for alt text
- Fixed links on slides that couldn't be clicked next to a tall logo
- Fixed empty header and extra space in presentations without logos
- Added a usage page and a menu with the demos

## v1.0.2

- Header logos now scale proportionally with reveal.js's zoom factor, so they grow/shrink together with slide content instead of staying a fixed pixel size on large or small screens
- Reorganized files and cleaned up code

## v1.0.1

- Reorganized lua code
- Renamed to revealjs-header
- Simplified custom lua
- Added github actions

## v1.0.0

- Initial release
