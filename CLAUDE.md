# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

This repo hosts the public web presence and brand package for
**weathership.org**. Signals is the foundation those pages describe.
Modeled on the sibling `gaius` project.

Two deploy targets, same Cloudflare account:

- **Production** — `weathership.org` (Worker `weathership-web`,
  weathership.org zone). Released via `just web-release`.
- **Development** — `weathership.zndx.org` (Worker `weathership-web-dev`,
  zndx.org zone). Iterated via `just web-deploy`.

The default `wrangler deploy` (and `just web-deploy`) goes to **dev** so
production is never the accidental outcome of a routine deploy.

## Repo layout

- `brand/` — canonical source-of-truth for marks, colors, type, voice,
  and copy. Edit here; the site reflects it. Don't hand-edit PNGs:
  they're regenerated from SVG masters by `just brand-render`
  (`brand/render-pngs.sh` → `rsvg-convert` + `optipng`).
- `web/` — Astro static site + Cloudflare Worker (Hono shim).
  - `src/worker.ts` is the Worker entry; `/health` returns `ok`,
    everything else falls through to the `assets` binding.
  - `src/lib/brand-assets.ts` is a hand-maintained enumeration of
    asset variants (logo, colors, social, type ramp). Update it when
    you add a new SVG or token; otherwise the media-kit pages don't
    surface it. `features/brand.feature` will fail if the
    enumeration diverges from `brand/logo/`.
  - `scripts/sync-brand.mjs` runs as a `prebuild` step and mirrors
    `brand/` into `web/public/brand/` plus conventional root paths
    (`/favicon.svg`, `/og.png`, etc.). `web/public/brand/` is build
    artifact (gitignored), not source.
  - `src/styles/global.css` imports `brand/colors/tokens.css`
    directly so kumo components and Astro pages share one source of
    palette truth.
- `docs/current/` — engineering mdbook (architecture, operations).
- `docs/scratch/<date>/` — session notes, time-stamped per global
  CLAUDE.md convention.
- `docs/archive/<quarter>/` — retired engineering docs.
- `features/` — Python `behave` BDD that hits the deployed site
  (`WEATHERSHIP_URL`, default `http://localhost:8787`).
- `pyproject.toml` — Python app project (uv-managed, no wheel build).
- `devenv.nix` / `devenv.yaml` — Nix dev shell (Python 3.12 + uv,
  Node 22 + pnpm, TypeScript, mdbook + d2 + mermaid, librsvg,
  optipng, just). `devenv.yaml` declares the `nixpkgs-python` input
  required by `languages.python.version`.

## Common commands

From the dev shell (direnv-loaded automatically in this dir):

```sh
just --list                 # see all recipes
just bootstrap              # one-shot: pnpm install + uv sync + brand-render
just web-dev                # Astro dev server (http://localhost:4321)
just web-build              # syncs brand/, builds Astro to web/dist/
just web-preview            # wrangler dev against built dist (http://localhost:8787)
just web-deploy             # build + wrangler deploy → DEV (weathership.zndx.org)
just web-release            # build + wrangler deploy --env production → PROD (weathership.org)
just web-typecheck          # astro check + tsc --noEmit
just docs-serve             # mdbook live preview
just docs-build             # mdbook build → docs/current/book/
just brand-render           # regenerate PNG renders from SVG masters
just behave                 # full BDD suite against $WEATHERSHIP_URL
just test                   # typecheck + smoke + brand
```

The first deploy from any machine: `pnpm exec wrangler login` from
inside `web/`.

## Architecture notes that matter when editing

- **The Worker is intentionally empty.** Don't add dynamic logic
  unless there's a reason it can't be a static page. The site is
  static-by-default; routes that need server-side compute go in
  `src/worker.ts` *before* the `*` catch-all.
- **Brand source-of-truth is `brand/`, not `web/public/brand/`.** The
  latter is rebuilt by `sync-brand.mjs`. If you edit a file in
  `web/public/brand/` directly, your change is wiped on the next
  build. CI builds always re-run sync.
- **Color tokens are imported, not duplicated.** `web/src/styles/global.css`
  does `@import "../../../brand/colors/tokens.css"`. If you add a
  new color, add it once in `brand/colors/tokens.css` and update
  `brand/colors/palette.md` and `web/src/lib/brand-assets.ts:COLOR_TOKENS`.
- **Integrations** (`web/src/data/integrations/`, `/integrations/`)
  mirrors Projects (same card + article layout) and is **nav-only** —
  not a landing section. Lead order: Metabase, Metaflow, Marquez,
  Hermes, Miro (`preview`). Metabase is AGPL and stays out of the
  Signals tree.
- **Project surfacing is gated by `status`.** The landing card grid
  shows at most six `status: active` projects (Nautilus is the
  full-width band instead of a card; SDG strategy and Kvasir are
  all-projects only). The `/projects/` index shows every status. Use
  `status: preview` for projects that have a public repo but aren't
  yet ready for landing-page promotion (Vigil follows this pattern —
  repo is live, README is in flux). Use `visibility: stealth` (with
  no `repo`/`docs`) for projects we want to hint at without naming;
  the card renders muted on `/projects/`. Currently no project uses
  `visibility: stealth` — Reach graduated out of it. Signals is
  order 1 and is the foundation the rest of the copy assumes.
- **Behave hits the deployed URL.** Tests are not unit tests of TS
  modules — they're acceptance tests against a serving target. Run
  `just web-preview` (or deploy and hit prod) before `just behave`.

## DNS & deploy

Custom domain bindings are set via the Cloudflare workers/domains API,
not in `wrangler.jsonc`, matching the gaius pattern. See
`docs/current/src/operations/dns.md` for command-level details.

API tokens are declared in `secretspec.toml` (names only) and provided
per environment (local dotenv `.env`, CI process env). Same names
wrangler already uses. `just web-deploy` / `just web-release` run under
`secretspec run`. See `docs/current/src/operations/secrets.md`.

- `CLOUDFLARE_API_TOKEN` — account-scoped; deploys workers, manages
  custom domain bindings on both zones.
- `CLOUDFLARE_ACCOUNT_ID` — account that owns both workers.
- `CF_WX_API_TOKEN` — zone-scoped to `weathership.org`; used for DNS
  record management on that zone (e.g., the one-time apex cleanup).

GitHub Actions:
- `.github/workflows/docs.yml` — mdbook → GitHub Pages (path:
  `docs/current/**`).
- `.github/workflows/deploy.yml` — Astro + wrangler deploy (path:
  `web/**`, `brand/**`). Push-to-main → dev. Production releases
  require explicit `gh workflow run deploy.yml -f target=production`.
  Requires `CLOUDFLARE_API_TOKEN` and `CLOUDFLARE_ACCOUNT_ID` repo
  secrets.

## Conventions

- Per global CLAUDE.md: prefer `uv run` over `python` when uv is
  available. Save session summaries to
  `docs/scratch/$(date --iso-8601)/HHMMSS_<topic>.md`.
- Per project: never commit raster assets that should have come from
  SVG masters. If a PNG is needed at a new size, add it to
  `render-pngs.sh` and rerun `just brand-render`.
- Per project: brand text files are publication-ready, not
  placeholders. Don't ship "TODO" copy.
