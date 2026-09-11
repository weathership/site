# weathership.org — task recipes
# `just --list` from the dev shell to see what's available.

set shell := ["bash", "-uc"]

# Default: list recipes.
default:
    @just --list

# --- docs (mdbook) ----------------------------------------------------

docs-serve:
    mdbook serve docs/current

docs-build:
    mdbook build docs/current

docs-clean:
    rm -rf docs/current/book

# --- web (Astro + Worker) ---------------------------------------------

web-install:
    cd web && pnpm install

web-dev:
    cd web && pnpm dev

web-build:
    cd web && pnpm build

web-preview:
    cd web && pnpm preview

# Deploy to dev (weathership.zndx.org). Day-to-day target.
# `--env=""` explicitly selects the top-level environment (dev), silencing
# wrangler's ambiguity warning when env blocks are present.
web-deploy:
    just _wrangler-deploy ""

# Release to production (weathership.org). Explicit verb on purpose —
# dev iterates with `just web-deploy`, releases use `just web-release`.
web-release:
    just _wrangler-deploy production

web-typecheck:
    cd web && pnpm typecheck

web-clean:
    rm -rf web/dist web/.astro web/public/brand

# --- brand ------------------------------------------------------------

brand-render:
    bash brand/render-pngs.sh

brand-check:
    uv run behave features/brand.feature

# --- secrets (SecretSpec) ---------------------------------------------
# Names in secretspec.toml; values in the provider (dotenv .env locally).
# Same Cloudflare keys wrangler already uses.

# wrangler under secretspec. `env` is the wrangler --env value (empty = dev).
_wrangler-deploy env:
    #!/usr/bin/env bash
    set -euo pipefail
    if ! command -v secretspec >/dev/null 2>&1; then
      echo "secretspec not on PATH — enter the devenv shell (direnv allow .)" >&2
      exit 1
    fi
    exec secretspec run \
      --provider "${SECRETSPEC_PROVIDER:-dotenv}" \
      --profile "${SECRETSPEC_PROFILE:-default}" \
      -- bash -c 'cd web && pnpm run build && pnpm exec wrangler deploy --env="{{env}}"'

# Copy declared Cloudflare keys from this shell into .env (gitignored).
# Values are never printed. Re-run after rotating the parent direnv keys.
secrets-import-env:
    #!/usr/bin/env bash
    set -euo pipefail
    python3 - <<'PY'
    import os
    from pathlib import Path

    keys = (
        "CLOUDFLARE_API_TOKEN",
        "CLOUDFLARE_ACCOUNT_ID",
        "CF_WX_API_TOKEN",
        "CLOUDFLARE_ZONE_ID",
    )
    missing = [k for k in keys[:2] if not os.environ.get(k)]
    if missing:
        raise SystemExit(
            "missing in this shell (required for wrangler): " + ", ".join(missing)
        )
    lines = []
    present = 0
    for k in keys:
        v = os.environ.get(k)
        if not v:
            continue
        present += 1
        if any(c in v for c in ' \n\t#"\''):
            escaped = v.replace("\\", "\\\\").replace('"', '\\"')
            lines.append(f'{k}="{escaped}"')
        else:
            lines.append(f"{k}={v}")
    Path(".env").write_text("\n".join(lines) + "\n")
    print(f"wrote {present} declared keys to .env")
    PY

secrets-check:
    #!/usr/bin/env bash
    set -euo pipefail
    if command -v secretspec >/dev/null 2>&1; then
      secretspec check --no-prompt \
        --provider "${SECRETSPEC_PROVIDER:-dotenv}" \
        --profile "${SECRETSPEC_PROFILE:-default}"
    else
      echo "secretspec CLI not on PATH — checking dotenv .env" >&2
      python3 - <<'PY'
    from pathlib import Path
    required = ("CLOUDFLARE_API_TOKEN", "CLOUDFLARE_ACCOUNT_ID")
    env = {}
    p = Path(".env")
    if p.exists():
        for line in p.read_text().splitlines():
            s = line.strip()
            if not s or s.startswith("#") or "=" not in s:
                continue
            k, _, v = s.partition("=")
            env[k] = v.strip().strip('"').strip("'")
    missing = [k for k in required if not env.get(k)]
    if missing:
        raise SystemExit("missing in .env: " + ", ".join(missing))
    print("PASS: required keys present in .env")
    PY
    fi

# --- behave (BDD) -----------------------------------------------------

behave:
    WEATHERSHIP_URL="${WEATHERSHIP_URL:-http://localhost:8787}" uv run behave features/

behave-smoke:
    WEATHERSHIP_URL="${WEATHERSHIP_URL:-http://localhost:8787}" uv run behave features/site.feature

# --- aggregates -------------------------------------------------------

build: web-build docs-build

test: web-typecheck behave-smoke brand-check

# --- one-shot bootstrap -----------------------------------------------

bootstrap: web-install
    uv sync
    just brand-render
    @echo
    @echo "✓ ready. try: just web-dev    or    just docs-serve"
