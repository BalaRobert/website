# Bala Research (Jekyll)

Site for **[Bala Research](https://balaresearch.com)** — essays, notes and annual letters by Robert Bala. Static Jekyll: no JavaScript, self-hosted fonts, no third-party requests in the page.

This repository is **public**.

## Site structure

| Path | Purpose |
|------|---------|
| `/` | Home (featured essay, projects, editorial rows) |
| `/writing/` | Writing archive (topics and formats) |
| `/topics/<slug>/` | Topic listings (`_data/topics.yml`) |
| `/writing/:year/:title/` | Posts (`_posts/`) |
| `/projects/`, `/about/` | Static pages |
| `/feed.xml` | RSS (jekyll-feed) |
| `/sitemap.xml` | Sitemap (jekyll-sitemap; empty topics omitted) |

Canonical site URL: `url: https://balaresearch.com` in `_config.yml` only (`baseurl` is empty). Use relative links in Markdown content.

## Brand guidelines (brief)

- **Palette** (CSS custom properties in `assets/css/style.css`): deep green `#12332b`, link green `#1f6b52`, amber accent `#e9a23b`, warm paper `#f6f1e7`, ink `#1b2421`.
- **Logo**: block “B” mark (`assets/images/logo-header.svg`) beside the wordmark in the header and footer. Author monogram **RB** in circular badges is Robert Bala’s initials; the mark represents Bala Research.
- **Typography**: Newsreader (headings, display) and Inter (UI and body), self-hosted WOFF2 under `assets/fonts/` with licenses in `assets/licenses/`.
- **Imagery**: original editorial illustrations under `assets/images/`; topic defaults under `assets/images/topics/`. Social sharing uses 1200×630 JPEG (`og.jpg` site-wide; per-topic `*-og.jpg` where provided).
- **Accessibility**: maintain WCAG AA contrast; decorative images use `alt=""`; navigation targets at least ~40px tap height.

## Local preview

```bash
bundle install
bundle exec jekyll serve
```

Preview drafts: `bundle exec jekyll serve --unpublished`.

Production-style build (omits `published: false` posts):

```bash
JEKYLL_ENV=production bundle exec jekyll build
```

CI runs the same checks as below on pull requests and `main`.

## Adding a post

1. Add `_posts/YYYY-MM-DD-your-slug.md` with front matter:
   - **Required:** `title`, `date`, `topic` (slug in `_data/topics.yml`), `format`, `summary`, `tags`, `published`
   - **Optional:** `description` (meta; defaults to `summary`), `kicker` (home hero label), `hero` (home hero image basename under `assets/images/`, without extension), `cover` (article page cover; defaults to `article-cover`), `cover_alt`, `card` or `card_image` (list/card thumbnail), `og_image` (1200×630 JPEG basename, without `.jpg`; defaults to `topics/<topic>-og` or site `og`), `pull_quote` (home pull quote), `essay_sections` (home rows when few posts exist: `id`, `title`, `summary`, `image`), `hypothetical`, `draft`, `sample`, `updated`
   - **Image fallbacks:** unknown `topic` slugs use site `hero` / `og` for hero and social images, and `topics/<known-topic>` card art when topic assets exist in `_data/topics.yml`.
2. Preview with `bundle exec jekyll serve --unpublished` before setting `published: true`.

### Before publishing

Keep posts at `published: false` until approved. Unpublished sources remain visible in this public repository and its history.

- Robert has approved the final text
- Facts and external links rechecked
- Privacy review (no confidential or identifying detail you intend to withhold)
- `date` matches publication day; filename date aligned if needed
- Remove `draft` / `sample` when going live; keep `hypothetical: true` for unofficial explorations

## Contact email

Set `contact_email` in `_config.yml` to show a mailto link in the footer, About page, and post discussion block. Leave it empty to hide email everywhere.

## Publishing to production (`main`)

Deployment is **manual** only; do not expect automatic deploys on push.

1. Merge to `main` when ready.
2. GitHub → **Settings** → **Pages**: source **GitHub Actions** (not “Deploy from a branch”).
3. Custom domain `balaresearch.com` in GitHub (no `CNAME` file in this repo). Configure DNS per GitHub’s instructions; enable **Enforce HTTPS** when offered.
4. Repository variable: **Settings** → **Secrets and variables** → **Actions** → **Variables** → `PAGES_ENABLED` = `true` on `main` when you intend to deploy.
5. **Actions** → **Deploy to GitHub Pages** → **Run workflow** (`workflow_dispatch` on `main` only).
6. Confirm `https://balaresearch.com` serves the new build.

The stylesheet URL is cache-busted via `css_version` in `_config.yml` when styles change.

## CI

On pull requests and pushes to `main`:

- Preview build with `--unpublished`, production build, html-proofer (internal links, images, hashes)
- `scripts/verify_unpublished_not_in_production.rb`
- `scripts/verify_build_output.rb` (canonical/`og:url`, sitemap, feed, robots, no top-level `research/`)

## Fonts

Inter and Newsreader are redistributed under the SIL Open Font License 1.1. Full license texts: `assets/licenses/inter-OFL.txt`, `assets/licenses/newsreader-OFL.txt`.