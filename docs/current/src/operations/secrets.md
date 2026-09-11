# Secrets (SecretSpec)

This repo uses [SecretSpec](https://secretspec.dev/) with
[devenv integration](https://devenv.sh/integrations/secretspec/) so
Cloudflare credentials are **declared** in-repo and **provided** per
environment. The names are the ones wrangler already reads.

## Layout

| File | Role |
|------|------|
| `secretspec.toml` | Declares secret *names* and descriptions — **never values** |
| `devenv.yaml` → `secretspec:` | Enables SecretSpec (`provider: dotenv`, `profile: default`) |
| `.env` (gitignored) | Local dotenv provider. Seed with `just secrets-import-env` |
| `.env.example` | Empty names for a new checkout |

## Declared names

| Name | Required | Used by |
|------|----------|---------|
| `CLOUDFLARE_API_TOKEN` | yes | `wrangler deploy`, workers/domains API |
| `CLOUDFLARE_ACCOUNT_ID` | yes | wrangler / workers API |
| `CF_WX_API_TOKEN` | no | weathership.org zone DNS |
| `CLOUDFLARE_ZONE_ID` | no | DNS with `CF_WX_API_TOKEN` |

Routine deploys need the first two. The zone-scoped pair is for DNS
work described in [DNS](./dns.md).

## Local workflow

The keys `just web-release` already uses (currently in the parent
direnv environment) are the source of truth. Copy them into this
project's provider once:

```sh
just secrets-import-env   # writes gitignored .env; does not print values
just secrets-check
just web-deploy           # → weathership.zndx.org, under secretspec run
just web-release          # → weathership.org, under secretspec run
```

`just web-deploy` and `just web-release` wrap wrangler in
`secretspec run --provider dotenv`. They fail if `secretspec` is not
on `PATH` (enter the devenv shell) or if a required name is missing.

```sh
# one-off, any command:
secretspec run -- pnpm exec wrangler whoami
```

Do not paste token values into the justfile, wrangler config, or docs.

## Providers

| Provider | Use |
|----------|-----|
| `dotenv` | Default local (`.env`) |
| `env` | CI: secrets already in the process environment, same names |
| `keyring` | Per-machine OS keyring when you switch to it |

```sh
devenv --secretspec-provider env shell
SECRETSPEC_PROVIDER=env just web-deploy
```

## CI

`.github/workflows/deploy.yml` injects `CLOUDFLARE_API_TOKEN` and
`CLOUDFLARE_ACCOUNT_ID` into the job environment — that is the `env`
provider, same names as `secretspec.toml`. Local releases still go
through `just web-release` (dotenv). A `git push` to main does not
ship production.
