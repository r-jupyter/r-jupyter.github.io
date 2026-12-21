# AGENTS.md

Instructions for coding agents and contributors.

## What this is

The Quarto website of r-jupyter, served at the root of
<https://r-jupyter.github.io>. Design:
[r-jupyter/roadmap#17](https://github.com/r-jupyter/roadmap/issues/17).
The README says what is where.

## Invariants

- **The menus are the pkgdown template's.** The *R packages* and
  *JupyterLab extensions* menus in `_quarto.yml` list the same entries as
  `inst/pkgdown/BS5/_pkgdown.yml` in r-jupyter/jupyter.pkgdown. Change both
  together, until they come from one file. Link a package's pkgdown site
  once it has one, and its repository until then.
- **The look is the pkgdown template's.** `_theme/` follows
  `inst/pkgdown/BS5/extra.scss` of jupyter.pkgdown, and `assets/` holds
  copies of its images and of the organisation's avatar
  (r-jupyter/.github, `avatar/`). A change to the theme goes to both.
- **Nothing released is claimed before it is.** Say what exists, what is
  merged but unreleased (the preview), and what is a design.
- **Articles link, not copy.** Protocols stay in their `PROTOCOL.md`,
  reference in the packages' sites, designs in the roadmap's issues.
- Asset urls in the theme start at the root (`/assets/...`): Quarto
  resolves relative ones against each page.

## Checks

- `quarto render` without errors. Warnings about empty listings are
  expected until their first article.
- Look at a changed page in both the light and the dark theme.
- The `publish` workflow renders the site on every pull request.
