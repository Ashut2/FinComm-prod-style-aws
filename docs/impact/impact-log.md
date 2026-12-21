# Impact log

One line per measurement. Rule: a number goes here only if I measured it myself and can name where.
Projections go in the second table and always show their assumptions.

## Measured (my own results)

| Date | What | Result | Evidence |
|---|---|---|---|
| 2026-12-21 | All 7 services (db, product_catalog, recommendation, currency, cart, valkey-cart, frontend) from nothing with one command: `docker compose up -d --wait` after `down -v` | 10.553 s (`real`), one run, images already built; all 7 containers `Up`; 10 products returned | `time` output; `docker compose ps -a`; `sl-007.md`. Scope: build and pull time not included. `--wait` returned before the frontend answered its first request (about 1.7 s later) |
| 2026-10-25 | Whole stack (Postgres + product-catalog) from nothing with one command: `docker compose up -d --wait` after `down -v` (network, volume and containers recreated, `init.sql` re-run) | 7.05 s (`real`), one run, warm cache; both services healthy; 10 products returned | `time` output; `docker ps`; `scripts/product-catalog/verify_data.py`; scope: images already built and cached, so build and pull time are not included |
| 2026-10-13 | product-catalog image, single-stage -> multi-stage on `scratch` | 1.35 GB -> 33.1 MB (about 40x smaller); still serves 10 products | `docker images fincomm/product-catalog` (`:dev` vs `:multistage`); `scripts/product-catalog/verify_data.py` |
| 2026-10-02 | product-catalog Docker build, cold (`--no-cache`) | 102.6 s | `docs/notes/docker-layer-cache-test.md` |
| 2026-10-02 | Same build, nothing changed | 3.76 s (about 27x faster) | same |
| 2026-10-02 | Same build after a one-line `main.go` edit | 28.06 s (about 3.7x faster, about 75 s saved) | same |
| 2026-09-29 | product-catalog image size, single-stage | 1.35 GB | Docker Desktop, `fincomm/product-catalog:dev` |
| 2026-09-30 | Containerised service serving real data from Postgres | 10 products returned | `scripts/product-catalog/verify_data.py` |
| 2026-10-01 | Container-name DNS, user-defined network vs default bridge | resolves vs "bad address" | Block 2 notes, tracker 1 Oct |
| 2026-09-02 | Incident #001: SSH failure, 2 root causes | about 5 h to diagnose (my own estimate) | `docs/incident-temp/incident-001-ssh-timeout.md` |
| 2026-09 | Network layer defined as code | 9 Terraform resources, remote state in S3 | `terraform/vpc_foundations/` |

## Pending measurements (capture when they happen)
- Time to rebuild the VPC from scratch with `terraform apply`.
- Monthly AWS cost of the running stack.

## Projections (assumptions stated, not measured)

| Claim | Assumptions | Result |
|---|---|---|
| Cached builds save team time | 50 builds/day, warm cache, 75 s saved each | about 62 min/day |

Caveat: CI runners often start with a cold cache, so the real saving can be lower. Say so when presenting it.

## Never claim
- Revenue, users, uptime, or cost savings. This project has none of these.
- Anything that sounds like a company outcome without saying it's a projection.
