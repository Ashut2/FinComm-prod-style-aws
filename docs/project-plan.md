# FinComm — current status and next steps

**Updated: 2026-12-10**

## Where we are

- Docker Compose runs 7 services: `db`, `product_catalog`, `recommendation`, `currency`, `cart`, `valkey-cart`, `frontend`.
- Checked: product prices in EUR, and adding and reading a cart item through the frontend API ([`sl-006.md`](scratch-logs/sl-006.md)).
- Not checked: the browser flow, emptying the cart, and a clean start of the full stack.
- ECR: the `fincomm/frontend` repository is applied and the frontend image is pushed (push returned a digest).
- `currency` still uses the upstream `latest` image instead of a build from `application/currency`.
- Terraform: VPC and EC2 code exists; IAM is planned, not applied.
- `.github/workflows/build.yaml` is a stub.
- No containers run on AWS yet.

## Tomorrow (in order)

| # | Task | Who | Done when |
|---|---|---|---|
| 0 | Recall: questions in `docs/notes/difficult-points-dockerfile-and-ecr.md` and `docs/concepts/compose-names-and-depends-on.md`, without looking | Me | Answered, gaps noted |
| 0b | **Debug first:** products missing at localhost:8080, steps in [`sl-007.md`](scratch-logs/sl-007.md) | Me, hints from Claude after a timebox | Cause found, fix logged |
| 1 | ECR: change to `for_each` with a `moved` block for `product-catalog`, `recommendation`, `cart` | Me, with review | Plan shows 3 to add, 0 to destroy; applied |
| 2 | Build and push those three images, tagged with the Git SHA | Me | Three digests |
| 3 | Clean start: `docker compose down -v`, then `time docker compose up -d --wait` | Me | All 7 services up, time in `docs/impact/impact-log.md` |
| 4 | Browser check: list products, switch currency, add to cart, view cart | Me | Works, or failure logged |

Stretch: log the cart image size (1.62 GB build stage to 120 MB final) in the impact log, and write a push script.

## Later

GitHub Actions build and push, build `currency` from source, instance role and Docker on EC2, then Kubernetes. A clean destroy-and-rebuild practice run before recording the demo video.

## Demo scope

Product listings, recommendations and a visible cart. Checkout is out of scope.
