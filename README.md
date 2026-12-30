# Robert Bala — personal site (Jekyll)

Private draft of [Robert Bala](https://github.com/BalaRobert)'s English website and **Bala Research** blog. Built with minimal Jekyll (no JavaScript, no third-party fonts or analytics).

## Local preview on a Mac

1. **Install Ruby** (if needed) with Homebrew:

   ```bash
   brew install ruby
   ```

   Follow the shell instructions Homebrew prints so `gem` and `bundle` use the Homebrew Ruby, not the system one.

2. **Clone and check out this branch** (replace the branch name with the one from your pull request):

   ```bash
   git clone https://github.com/BalaRobert/website.git
   cd website
   git fetch origin
   git checkout cursor/bala-personal-site-3192
   ```

3. **Install gems and serve** (includes draft/sample posts):

   ```bash
   bundle install
   bundle exec jekyll serve --unpublished
   ```

4. Open [http://localhost:4000](http://localhost:4000).

The sample post uses `published: false`. **`--unpublished` is for local review and CI only.** A normal production build omits it:

```bash
JEKYLL_ENV=production bundle exec jekyll build
```

If this repository were ever made public, `published: false` would **not** hide that file from anyone with read access to the repo—only from the built site.

## Site URL later

The canonical site URL is set in **one place**: `url` in `_config.yml` (currently `http://localhost:4000`). `baseurl` is empty. Use relative links in content; update `url` when you choose a domain. Do not add a `CNAME` or domain name to the repo until you intend to deploy.

## Adding a post

1. Create a file in `_posts/` named `YYYY-MM-DD-your-slug.md`.
2. Front matter (required fields):

   ```yaml
   ---
   title: "Your title"
   date: YYYY-MM-DD
   updated:          # optional; omit or leave blank if never updated
   topic: data-and-automation   # or systems-and-architecture, organization, ideas
   format: Essay                 # or Note, or Annual letter
   summary: "One-line summary for cards and metadata."
   tags: [optional-tag]          # products/projects as tags, not navigation
   hypothetical: false           # set true for personal explorations (shows notice once)
   published: true
   ---
   ```

3. Set `topic` to a slug from `_data/topics.yml`. Do not duplicate draft or hypothetical notices in the body if you use `draft`/`sample` or `hypothetical` in front matter—the post layout renders them once.

4. Preview with `bundle exec jekyll serve --unpublished` if `published: false`.

## Layout overview

- Home (`/`), Bala Research hub (`/research/`), topic listings under `/research/<topic>/`, posts at `/research/:year/:title/`
- RSS: `/research/feed.xml` (via jekyll-feed)
- Sitemap: `/sitemap.xml` (jekyll-sitemap); `robots.txt` points to it at build time

## CI

GitHub Actions builds with `--unpublished`, checks internal links, and verifies that a production build completes without the unpublished sample post.