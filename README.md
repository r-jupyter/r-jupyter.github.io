# r-jupyter.github.io

The website of [r-jupyter](https://github.com/r-jupyter), at
<https://paon.science>, built with [Quarto](https://quarto.org).
Design: [r-jupyter/roadmap#17](https://github.com/r-jupyter/roadmap/issues/17).

The R packages' sites are not here: each package builds its own with
pkgdown, at `paon.science/<package>/`, with the template
[jupyter.pkgdown](https://github.com/r-jupyter/jupyter.pkgdown). This site
takes the root, and both share the look. The site is organised by feature:
each pairs an R package with a JupyterLab extension, and its page links to
both.

## What is where

| Path | What |
| --- | --- |
| `index.qmd` | The home page: what r-jupyter is, and its features |
| `get-started.qmd` | How to try it: the preview today, releases later |
| `demos/` | The demo notebooks, as cards, and a page for each: how to run it, and its article. The notebooks are in [r-jupyter/notebooks](https://github.com/r-jupyter/notebooks) |
| `sponsor.qmd` | The sponsor tiers, which are those of [r-jupyter](https://github.com/sponsors/r-jupyter) on GitHub: change both together. Lists the sponsors |
| `advertising.qmd` | What the ads at the end of articles are, and what they never do |
| `features/` | The features, each an R package and a JupyterLab extension, presented together |
| `develop/` | Articles for those who build extensions, R packages or JupyterLab extensions |
| `blog/posts/` | The blog: releases, design notes and demos, one folder per post |
| `_blog/` | The header of posts: `title-block.html`, and `post.lua`, which fills it |
| `_honeycomb.qmd` | The features as a honeycomb, included in the home page and in articles: in grey until their package is released |
| `_quarto.yml` | Navigation bar, footer, theme |
| `_theme/` | The peacock theme: `light.scss`, `dark.scss`, and `rules.scss` for both |
| `assets/` | The logo, from r-jupyter/.github, and the feathers and the eye, from jupyter.pkgdown |
| `assets/hexes/` | The logos of the packages, copies of their `man/figures/logo.svg`, for `_honeycomb.qmd`. `dev/logo/` of [jupyter](https://github.com/r-jupyter/jupyter) draws them |

Planned articles are [issues labelled `article`](https://github.com/r-jupyter/r-jupyter.github.io/issues?q=is%3Aissue+label%3Aarticle).

## Build it

With [Quarto](https://quarto.org/docs/get-started/) installed:

```bash
quarto preview
```

serves the site and rebuilds pages as they change. `quarto render` builds
it into `_site/`. Asset urls in the theme start at the root (`/assets/`),
so open the site through `quarto preview` or a local server, not as files.

## Write a post

A folder in `blog/posts/`, named `YYYY-MM-DD-slug/`, with an `index.qmd`:

```yaml
---
title: "Notifications from R"
description: "notify() shows JupyterLab's own toasts, while the cell runs."
date: 2027-01-15
categories: [demos, notifications]
---
```

A post that opens with a photograph shows it above its title, with the credit
that follows it:

```markdown
![](https://images.unsplash.com/...){fig-alt="What the photograph shows"}

::: photo-credit
Photo by [Photographer](...) on [Unsplash](...) [🔍 [`iconographe::unsplash_search("...")`](https://github.com/tadascience/iconographe)]{.photo-found}
:::
```

The same address in `image`, in the front matter, shows it in the blog's list.
Authors show with a picture and a link when `blog/posts/_metadata.yml` has them,
in `avatars` and `author-urls`. A post with several authors lists them, and can
give a link of its own:

```yaml
author:
  - Romain François
  - name: Second Author
    url: https://example.com
```

A post ends with cards for its related articles, listed by the names of their
folders:

```yaml
related: [2026-12-24-hera-1.0.0]
```

Categories: one of `releases`, `design` or `demos`, then the features the
post is about. Screenshots of JupyterLab go next to the post, in light and
dark, as the packages' sites show them: see `.rj-screenshot` in
`_theme/rules.scss`.

Posts don't run code yet. Running R in the xeus-r kernel when the site
builds is planned; `execute: freeze: auto` is already set, so that CI will
only re-run what changed.

A post can come with a notebook that runs in the browser: it lives in
[r-jupyter/notebooks](https://github.com/r-jupyter/notebooks), which publishes it
in JupyterLite. Link to
`https://paon.science/notebooks/1.0.0/lab/index.html?path=<notebook>.ipynb`,
and add a page for the notebook in `demos/`, with an `image` for its card, and
screenshots of it in JupyterLab, in light and dark.

The buttons that open it in the browser are in `demos/_open-<notebook>.qmd`, which its
page and its article include. The second one opens it in [Notebook.link](https://notebook.link), at
`https://notebook.link/github/r-jupyter/notebooks/commit/<commit>/?path=1.0.0/files/<notebook>.ipynb`.
The link names a commit, so that the notebook and its packages stay as they were.
The logo in that button, `assets/notebook-link.svg`, belongs to QuantStack.

## Ads

Each post ends with one ad, from `_blog/ads.yml`: a sponsor's, or else ours. It is chosen
from the categories of the post, when the site is made (`_blog/ads.lua`), and left out of the
feed (`_blog/ads-feed.lua`). To stop them all, set `mode: none` in `_blog/ads.yml`. What
we promise readers and sponsors is in `advertising.qmd` and `sponsor.qmd`: a change to one
may need the others.

## Publishing

The `publish` workflow renders the site on every pull request, and deploys
it to GitHub Pages from `main`.

Open pull requests, drafts included, have a preview online, at
`https://paon.science/website-preview/pr-<number>/`. It follows them within
15 minutes or so: see [r-jupyter/website-preview](https://github.com/r-jupyter/website-preview).
