# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Is

Infrastructure-as-code repo for deploying Bugsink error tracking via Kamal 2. This is NOT application code -- it's deployment configuration. There is no build step, no tests, no linting.

## Commands

```bash
just init      # Generate .kamal/secrets from template with cryptographic values
just setup     # First-time server provisioning + deploy (kamal setup)
just deploy    # Subsequent deploys (kamal deploy)
just logs      # Follow app logs
```

## How It Works

`config/deploy.yml` is an ERB-templated Kamal 2 config. All site-specific values come from `.kamal/secrets` (gitignored) via `<%= ENV['...'] %>`. Optional features (SMTP, user registration) use ERB conditionals -- uncommenting a variable in `.kamal/secrets` automatically includes it in the deploy config. Users should never need to edit `deploy.yml`.

The `Dockerfile` is a one-liner `FROM` that re-tags the official Bugsink image for Kamal's build-push-deploy workflow.

## Key Design Decisions

- **PostgreSQL is a Kamal accessory** (not the primary service). Container name follows `<service>-<accessory>` pattern: `bugsink-db`. This name is used in `DATABASE_URL`.
- **No database ports published to host** -- only reachable via Docker's internal `kamal` network.
- **`BEHIND_HTTPS_PROXY=True`** is set because kamal-proxy terminates TLS. This configures secure cookies, CSRF protection, and `USE_X_REAL_IP` automatically.
- **`forward_headers` is intentionally commented out** (defaults to `false` with `ssl: true`). Only enable if a trusted CDN/load balancer sits in front of kamal-proxy.
- **PostgreSQL 17** is used because that's what Bugsink's official docker-compose sample uses.
- **`CREATE_SUPERUSER`** creates the admin account on first boot. It's safe to leave set -- Bugsink skips creation if the user already exists.
