# Bala Research (Jekyll)

Site for **[Bala Research](https://balaresearch.com)** — essays, notes and annual letters by Robert Bala. Minimal Jekyll: no JavaScript, no third-party fonts or analytics.

## Site structure

| Path | Purpose |
|------|---------|
| `/` | Home |
| `/writing/` | Writing archive (topics and formats) |
| `/topics/<slug>/` | Topic listings (`_data/topics.yml`) |
| `/writing/:year/:title/` | Posts (`_posts/`) |
| `/projects/`, `/about/` | Static pages |
| `/feed.xml` | RSS (jekyll-feed) |
| `/sitemap.xml` | Sitemap (jekyll-sitemap) |

Canonical site URL: `url: https://balaresearch.com` in `_config.yml` only (`baseurl` is empty). Use relative links in content.

## Local preview on a Mac

1. **Install Ruby** with Homebrew if needed: `brew install ruby` (use the Homebrew Ruby for `gem` / `bundle`).

2. **Clone and check out your branch:**

   ```bash
   git clone https://github.com/BalaRobert/website.git
   cd website
   git fetch origin
   git checkout cursor/bala-personal-site-3192
   ```

3. **Install and serve** (includes draft/sample posts):

   ```bash
   bundle install
   bundle exec jekyll serve --unpublished
   ```

4. Open [http://127.0.0.1:4000](http://127.0.0.1:4000) (Jekyll’s default). Built HTML in CI uses `https://balaresearch.com` from `_config.yml`; only the local server address differs while previewing.

Production-style build (omits `published: false` posts):

```bash
JEKYLL_ENV=production bundle exec jekyll build
```

### Security note

The sample post is `published: false`, which keeps it out of the **built** site. **`published: false` does not hide the file in Git.** If this repository is ever made **public**, anyone can read the unpublished post and full git history. Keep the repo private until you intentionally publish that content or remove it from the tree.

## Adding a post

1. Add `_posts/YYYY-MM-DD-your-slug.md` with front matter (`title`, `date`, `topic`, `format`, `summary`, `tags`, `published`, optional `hypothetical` / `draft` / `sample`).
2. `topic` must match a slug in `_data/topics.yml`.
3. Preview drafts: `bundle exec jekyll serve --unpublished`.

## Before publishing a post

Keep every post at `published: false` until Robert has approved it.

- [ ] Robert has read and approved the final text.
- [ ] Recheck facts that change over time, including WebHarvest release and development status against [webharvest.org](https://webharvest.org) and the [WebHarvest repository](https://github.com/web-harvest/web-harvest), and check external links.
- [ ] Check privacy: no village name, family names, financial details, employer name or confidential information.
- [ ] On the day of publication, set `date` in the front matter to the actual publication date. If the filename has a different date, update the filename as well before the first publication.
- [ ] Remove `draft` and `sample` (or set both to `false`). Keep `hypothetical: true` if the post discusses unofficial future ideas.
- [ ] Preview with `bundle exec jekyll serve --unpublished`.
- [ ] Only then set `published: true`, after Robert's approval.

## Launch (GitHub Pages)

Do **not** enable anything until you are ready to go live. Complete the checklist in **Before publishing a post** for every post included in the launch. Posts that are not ready must remain `published: false`; remember that making the repository public also exposes unpublished posts and Git history.

Optional email: to show a public contact address on About, the home page, the footer and the reply section of posts, set `contact_email` in `_config.yml` to the verified address. While it is empty, no email link is rendered.

Typical sequence:

1. **Merge** this site to `main` (when you choose to merge the PR).
2. **GitHub** → repository **Settings** → **Pages**: set **Source** to **GitHub Actions** (not “Deploy from a branch”).
3. **Custom domain**: enter `balaresearch.com`, complete GitHub’s **domain verification** and enable **Enforce HTTPS** when offered. Configure DNS at your registrar (A/AAAA for apex and/or CNAME for `www` per GitHub’s current docs). **No `CNAME` file** in this repo — the domain is set in GitHub only.
4. **Repository variable**: Settings → Secrets and variables → Actions → Variables → add `PAGES_ENABLED` = `true` on `main` only when you intend to deploy.
5. **Run deploy**: Actions → **Deploy to GitHub Pages** → **Run workflow** (manual `workflow_dispatch` on `main`). The workflow is gated on `refs/heads/main` and `PAGES_ENABLED == 'true'`; it does not run on PRs or pushes by itself.
6. Confirm the live site serves HTTPS at `https://balaresearch.com`.

## CI

On pull requests and pushes to `main`: production-env preview build with `--unpublished`, production build, html-proofer, verification that `published: false` posts are omitted, and `verify_build_output.rb` on the built tree:

- no top-level `research/` directory;
- `canonical` and `og:url` in `<head>` on layout pages (skips root `google*.html` verification files);
- every sitemap `<loc>`, feed `<link href>` (not post body/summary), and `Sitemap:` in `robots.txt` use exactly `https://balaresearch.com` (host match, not substring).

Post copy and verification HTML are not scanned for `localhost` or `/research/`.