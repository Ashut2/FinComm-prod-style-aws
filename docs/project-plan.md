# FinComm — current status and next steps

**Updated: 2026-12-25**

## Where we are

- Docker Compose runs 7 services: `db`, `product_catalog`, `recommendation`, `currency`, `cart`, `valkey-cart`, `frontend`.
- Clean start verified: 4 fresh starts, all 7 up, 10 products; 10.553 s in the impact log. The `db` healthcheck now uses TCP ([`sl-007.md`](scratch-logs/sl-007.md)).
- Known gap: `--wait` returns before the frontend answers (no healthchecks on 4 services). `product_catalog` has no restart policy.
- ECR: four repositories (`frontend`, `product-catalog`, `recommendation`, `cart`) are applied, and one image per repository is pushed, tagged with the commit SHA `07f102c`.
- Verified in the browser: product list, recommendations on the product page. The `/undefined` 404s are unset telemetry, not a bug.
- Images (logo, product pictures) are missing because the image service is not in the stack.
- `currency` still uses the upstream `latest` image instead of a build from `application/currency`.
- Terraform: VPC and EC2 code exists; IAM is planned, not applied.
- `.github/workflows/build.yaml` builds the `cart` image on every push (added 23 Dec); first green run on 34e2d0e (38 s).
- No containers run on AWS yet.

## Next session (in order)

| # | Task | Who | Done when |
|---|---|---|---|
| 0 | Recall, from memory: why did `product_catalog` stop? What does `ps -a` show that `ps` doesn't? Why did `--wait` return too early? | Me | Answered, gaps noted |
| 1 | GitHub Actions step 1: build the `cart` image on every push (no AWS yet) | Me, with review | A green run |
| 2 | Step 2: log in to AWS with OIDC (no stored keys) | Me, with review | Login step succeeds |
| 3 | Step 3: push the image with the commit SHA as the tag | Me | Image visible in ECR |

Stretch: add `restart: unless-stopped` to `product_catalog`, and a browser check of adding to the cart.

## Later

Build `currency` from source, add the image service, instance role and Docker on EC2, then Kubernetes. A clean destroy-and-rebuild practice run before recording the demo video.

## Demo scope

Product listings, recommendations and a visible cart. Checkout is out of scope.
