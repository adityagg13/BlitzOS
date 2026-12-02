# BlitzOS website

Static one-pager. No framework, no build step, no third-party requests at runtime.

```
site/
  index.html
  favicon.ico
  robots.txt
  sitemap.xml
  .nojekyll          GitHub Pages: serve folders as-is
  assets/
    styles.css
    app.js
    fonts/           Inter (self-hosted, latin + latin-ext)
    img/             logo, OG card, wallpaper previews (1440 x 810 JPEG)
```

Total weight is about **856 KB**, fonts and images included.

## Preview

Open `index.html` directly, or serve the folder (no Python needed):

```powershell
powershell -ExecutionPolicy Bypass -File ..\tools\serve-site.ps1
```

Options: `-Port 8081`, `-NoOpen`. Any static server works too, e.g.
`python -m http.server 8080 --directory site`.

## Deploy

**Live:** https://adityagg13.github.io/BlitzOS/

### GitHub Pages (Actions)

Pages is set to **Source: GitHub Actions**. `.github/workflows/pages.yml`
uploads `site/` and deploys it on every push that touches the folder.

1. Push to `main`.
2. The **pages** workflow runs (about 15 s).
3. The site updates at the URL above.

### Custom domain

1. Buy the domain and create `site/CNAME` containing it on one line, e.g.
   `blitzos.dev`.
2. At your DNS provider:
   - `A` for `@` -> `185.199.108.153`, `185.199.109.153`, `185.199.110.153`, `185.199.111.153`
   - `CNAME` for `www` -> `adityagg13.github.io`
3. **Settings -> Pages -> Custom domain** -> enter it, tick *Enforce HTTPS*.
4. Update the absolute URLs in `index.html` (canonical, `og:url`, `og:image`,
   `twitter:image`), `sitemap.xml` and `robots.txt`.

When the final domain is known, also add it to `robots.txt` and generate a
`sitemap.xml` with absolute URLs.

## Page structure

| Section | Anchor | What's in it |
|---|---|---|
| Hero + app mockup | `#top` | headline, download buttons, playbook-run preview |
| Built for | - | AME Wizard, Windows 10/11, PowerShell, 7-Zip, GPL-3.0 |
| What one pass does | `#what` | 4 bento cards with mini mockups |
| How it works | `#how` | 3 numbered steps |
| Inside the pass | `#inside` | 4 switchable module panels |
| Look & feel | `#look` | wallpaper / lock-screen gallery |
| Stats | - | 2 builds / 180 tweak files / 6.7 MB / 100% open source |
| FAQ | `#faq` | 7 questions, accordion |
| Download | - | CTA card |
| Footer | - | links, socials, licence line |

## What to edit when links change

| What | Where |
|---|---|
| Discord invite | `discord.gg/gtjEQ3BHav` in `index.html` |
| YouTube | `youtube.com/@developerruntime` in `index.html` |
| GitHub repo | `github.com/adityagg13/BlitzOS` in `index.html` |
| Download | `github.com/adityagg13/BlitzOS/releases/latest` in `index.html` |
| Version | `v1.0.0` in the hero badge and step 01 |
| Package size | `6.7 MB` in the mockup and stat |
| Wallpapers | replace `assets/img/wall-*.jpg` (keep 1440 x 810) |
| Social card | `assets/img/og.png` (1200 x 630) |
| Favicon | `favicon.ico` + `assets/img/logo.svg` |
| Site URL | canonical/OG tags, `sitemap.xml`, `robots.txt` |

The download buttons point at the latest GitHub release. If the repo moves,
update those URLs plus the absolute site URL in the head, sitemap and robots.

## Design notes

- Palette: background `#070B12`, text `#EEF2F8`, accent `#4F8DFF`,
  secondary `#7C6CFF`, hairlines `rgba(224,236,255,.08)`.
- Type: Inter (self-hosted, variable 400-800), tight tracking on headings.
- Motion: scroll-reveal via `IntersectionObserver`, count-up stats, animated
  progress bar. Everything respects `prefers-reduced-motion`.
- Accessibility: Lighthouse 100 (a11y + best practices). Tabs are keyboard
  navigable (arrow keys), FAQ uses native `<details>`.
- Mobile: below 880 px the nav collapses into a toggle menu; below 620 px
  layout goes single-column.
