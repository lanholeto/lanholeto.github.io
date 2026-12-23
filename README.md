# lanholeto.github.io

Personal website of Luís Adriano Anholeto, built with [Quarto](https://quarto.org).

## Updating the site in RStudio

1. Open `Luis-Anholeto_portfolio.Rproj`.
2. Edit a page (`.qmd`).
3. Build tab → **Render Website**. The result goes to `docs/`.
4. Commit and push to `main`. GitHub publishes `docs/` within a few minutes.

## Common changes

Everything that grows over time lives in a data file. Add one block to the file, render, and every page that uses it updates.

| What is new | File to edit | Where it appears |
|:--|:--|:--|
| Paper, chapter, thesis, preprint | `publications/publications.yml` | Home, Publications, CV page, CV PDF |
| Presentation, abstract, talk | `data/talks.yml` | Talks & training, count on the home page |
| Course or certificate | `data/courses.yml` | Talks & training, count on the home page; also the CV and its PDF if marked `cv: true` |
| Event organized or attended | `data/events.yml` | Talks & training |
| News story or interview | `data/media.yml` | Home (newest four), Talks & training |

- **New plain-language post:** copy a folder inside `science/` and edit its `index.qmd`.
- **Rest of the CV** (jobs, education, grants): edit `cv/cv.qmd`. Rendering makes both the web page and the PDF.
- **Colours and fonts:** the first lines of `theme.scss`. The PDF font is in `fonts/`.
