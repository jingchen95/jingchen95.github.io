# jingchen95.github.io

Personal website of Jing Chen: https://jingchen95.github.io/

A static site with no build step. The content is in `index.html`, the styles in `stylesheet.css`, `assets/academic-glass.css` and `assets/research-projects.css`, and the scripts in `assets/`.

## Preview

```sh
python3 -m http.server 8000
```

Then open http://localhost:8000.

## Edit

All of these are in `index.html`. Copy an existing entry and change it.

- **News**: add an `<li class="news-entry">` to the list in `#news`. Set `datetime` to `YYYY-MM` (or `YYYY`); entries sort by it. The homepage shows the three newest, and "All news" shows the rest.
- **Publication**: add a `<tr data-tags="...">` to the `#publications` table, newest first.
  - `data-tags` takes a comma-separated list of the `data-tag` values in `#tagFilter`. Counts update automatically.
  - Put the year in `time` and the venue abbreviation in `.venue-badge` inside the `paper-year` cell. Add the class `publication-featured` to the row for a first-author paper. This shows ◆ for first authorship and ◇ for collaboration.
  - Add `selected` to `data-tags` to list a paper under the "Selected" filter, which is shown by default, and add a one-sentence `<p class="paper-highlight">` after `paper-venue`.
  - To show a figure, remove the `no-figure` class, move the year and venue into the `paper-venue` paragraph, and replace the `paper-year` cell with the following markup.

    ```html
    <td class="paper-media"><button type="button" class="zoom-figure" aria-label="Enlarge figure"><img src="images/paper/NAME.png" alt="NAME figure"><span aria-hidden="true">⤢</span></button></td>
    ```
- **Research & engineering project** — Copy an `<li>` in `#research-list`. Use `research-featured` for the two lead projects. Keep the short question or summary and paper links visible, with the full description and topics inside `<details>`. Each inline SVG has an accessible description. Its optional `data-demo` selects the animation in `assets/research-projects.js`. Omit the attribute for a static diagram. The layout is in `assets/research-projects.css`.
- **European project**: add an `<li>` to `#project-list`. Use `<a class="project-row" href="...">` if it has a website, or `<div class="project-row">` if not.
- **CV**: replace `files/Jing_Chen_CV.pdf` with a version that has no phone number or street address, then run `scripts/render_cv.sh` to update the pages shown in the CV window. It needs `poppler` and `webp`.
- **Intro ("Meet me")**: edit the `#intro-story` dialog. It is a silent slideshow with no audio; `data-seconds` sets how long each slide stays. The Chinese text goes in the element and the English text in `data-en`.
- **Logo**: the JC monogram is in `images/logo/` (dark and light, for reuse elsewhere). `scripts/render_icons.sh` holds its geometry and writes those files and all favicons; small sizes use a simplified version. The header copy in `index.html` is animated in `assets/academic-glass.css`. After changing a favicon, raise `?v=` on the icon links.
- **Sharing image**: edit the text in `images/social-preview.svg`, then run `scripts/render_social_preview.sh` to update the PNG that LinkedIn, Slack and others show.

## Deployment

A push to `main` runs `.github/workflows/pages.yml`, which publishes only the files listed in `scripts/stage_site.sh`. The workflow is also scheduled for Mondays at 06:43 UTC. It writes the Google Scholar citation count directly into the published HTML and JSON. If the lookup fails, it tries the last published count before using the committed snapshot. An optional `SERPAPI_KEY` repository secret enables SerpApi as the first source.

To refresh the local snapshot, run `python3 scripts/fetch_scholar.py assets/gs_data_shieldsio.json --html index.html`. This uses the Python standard library. The local files do not change when GitHub Pages refreshes.

GitHub pauses scheduled workflows after 60 days without repository activity. Re-enable them from the Actions tab.

## Credit

The design is based on [w-r-s/w-r-s.github.io](https://github.com/w-r-s/w-r-s.github.io). The Outfit font is licensed under the SIL Open Font License (`assets/fonts/Outfit-OFL.txt`).
