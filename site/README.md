# BlitzOS website

Static one-pager. No framework, no build step, no third-party requests at runtime.

```
site/
  index.html
  favicon.ico
  robots.txt
  .nojekyll          GitHub Pages: serve folders as-is
  assets/
    styles.css
    app.js
    fonts/           Inter (self-hosted, latin + latin-ext)
    img/             logo, OG card, wallpaper previews (1440 x 810 JPEG)
```

Total weight is about **854 KB**, fonts and images included.

## Preview

Open `index.html` directly, or serve the folder (no Python needed):

```powershell
powershell -ExecutionPolicy Bypass -File ..\tools\serve-site.ps1
```

Options: `-Port 8081`, `-NoOpen`. Any static server works too, e.g.
`python -m http.server 8080 --directory site`.

## Deploy

### GitHub Pages (free)

1. Push the repo to GitHub.
2. **Settings -> Pages**.
3. Source: *Deploy from a branch* -> branch `main`, folder `/site` -> **Save**.
4. Live at `https://<user>.github.io/<repo>/` in a minute or two.

`.nojekyll` is already included.

### Custom domain

1. Create `site/CNAME` containing the domain on one line, e.g. `example.com`.
2. At your DNS provider:
   - `A` for `@` -> `185.199.108.153`, `185.199.109.153`, `185.199.110.153`, `185.199.111.153`
   - `CNAME` for `www` -> `<user>.github.io`
3. **Settings -> Pages -> Custom domain** -> enter it, tick *Enforce HTTPS*.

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

## What to edit when more links exist

| What | Where |
|---|---|
| Discord invite | `discord.gg/gtjEQ3BHav` in `index.html` |
| YouTube | `youtube.com/@developerruntime` in `index.html` |
| Version | `v1.0.0` in the hero badge and step 01 |
| Package size | `6.7 MB` in the mockup and stat |
| Wallpapers | replace `assets/img/wall-*.jpg` (keep 1440 x 810) |
| Social card | `assets/img/og.png` (1200 x 630) |
| Favicon | `favicon.ico` + `assets/img/logo.svg` |

There is no download URL yet, so the download buttons point at the Discord
server where the playbook is shared. Once a release URL exists, point the hero
CTA and the "Join the Discord" card button at it.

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
