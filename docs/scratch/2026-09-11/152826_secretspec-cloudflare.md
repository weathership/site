# SecretSpec for Cloudflare deploy keys

Route `just web-deploy` / `just web-release` through SecretSpec so
storage and access are declared, using the same names wrangler already
reads.

## What landed

- `secretspec.toml` — `CLOUDFLARE_API_TOKEN`, `CLOUDFLARE_ACCOUNT_ID`
  (required); `CF_WX_API_TOKEN`, `CLOUDFLARE_ZONE_ID` (DNS, optional).
- `devenv.yaml` `secretspec.enable` with `provider: dotenv`.
- `devenv.nix` adds `pkgs.secretspec` when the pin has it (0.8.2 here).
- `just secrets-import-env` copies those four names from the current
  shell into gitignored `.env` (no values printed).
- `just _wrangler-deploy` wraps wrangler in `secretspec run`.
- Docs: `operations/secrets.md`; deploy/dns/CLAUDE/README updated.

## Check

`just secrets-import-env` wrote 4 keys. `just secrets-check` (inside
`devenv shell`) resolved all four from dotenv. `secretspec run --
wrangler whoami` authenticated with the same account-scoped token.
Did not re-release production.

`.env` is gitignored. Pre-existing dirty `devenv.lock` left unstaged.
