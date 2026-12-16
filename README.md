# lanholeto.github.io

Personal website of Luís Adriano Anholeto, built with [Quarto](https://quarto.org).

## Updating the site in RStudio

1. Open `Luis-Anholeto_portfolio.Rproj`.
2. Edit a page (`.qmd`).
3. Build tab → **Render Website**. The result goes to `docs/`.
4. Commit and push to `main`. GitHub publishes `docs/` within a few minutes.

## Common changes

- **New paper:** add one block to `publications/publications.yml`. It then appears on the home page, the Publications page, the CV page and the CV PDF.
- **New plain-language post:** copy a folder inside `science/` and edit its `index.qmd`.
- **CV:** edit `cv/cv.qmd`. Rendering makes both the web page and the PDF.
- **Colours and fonts:** `theme.scss`.
