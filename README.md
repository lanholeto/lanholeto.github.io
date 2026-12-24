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
| Paper, chapter, thesis | `publications/publications.yml` | Home, Publications, CV page, CV PDF |
| Presentation, abstract, talk | `data/talks.yml` | CV page, CV PDF |
| Lecture, course taught, workshop | `data/teaching.yml` | CV page, CV PDF |
| Course or certificate | `data/courses.yml` | CV page, CV PDF |
| Event organized or attended | `data/events.yml` | CV page, CV PDF |
| News story or interview | `data/media.yml` | Home (newest four), CV page, CV PDF |

- **New plain-language post:** copy a folder inside `science/` and edit its `index.qmd`.
- **Rest of the CV** (jobs, education, grants, projects, supervision, committees, peer review, service): edit `cv/cv.qmd`. Rendering makes both the web page and the PDF.
- **Colours and fonts:** the first lines of `theme.scss`. The PDF font is in `fonts/`.
