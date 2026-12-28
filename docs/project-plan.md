# FinComm — current status and next steps

**Updated: 2026-12-28**

## Where we are

- Docker Compose runs 7 services: `db`, `product_catalog`, `recommendation`, `currency`, `cart`, `valkey-cart`, `frontend`.
- Clean start verified: 4 fresh starts, all 7 up, 10 products; 10.553 s in the impact log ([`sl-007.md`](scratch-logs/sl-007.md)).
- `db`, `product_catalog`, `cart` and `valkey-cart` have `restart: unless-stopped`.
- Product images, banner and logo show locally; they are bundled in the frontend.
- Known gap: `--wait` returns before the frontend answers (no healthchecks on 4 services).
- ECR: four repositories, one image each, tagged `07f102c`. The frontend image there has no pictures yet.
- OIDC: provider, `fincomm-github-ci` role and push permission (cart only) are applied. The workflow logs in to AWS and ECR with a green run. Notes: [`github-oidc-aws.md`](concepts/github-oidc-aws.md).
- `currency` still uses the upstream `latest` image.
- No containers run on AWS yet.

## Next session (in order)

| # | Task | Who | Done when |
|---|---|---|---|
| 0 | Recall, from memory: trust policy vs permissions policy? Which claim restricts the branch? Restart policy vs health check? | Me | Answered, gaps noted |
| 1 | Step 3: build and push `cart` from the workflow, tagged with the commit SHA | Me, with review | A new tag visible in ECR |
| 2 | Log the workflow run time and the ECR image size in the impact log | Me | Measured numbers recorded |

Hints for task 1: give the ECR login step an `id`, read the registry from its output, and use `github.sha` for the tag. The repositories are `IMMUTABLE`, so re-running a push for the same commit fails.

Stretch: push the other three services too (the role's permission must cover their repositories), and a browser check of adding to the cart.

## Later

Build `currency` from source, move images to S3 and CloudFront if wanted, instance role and Docker on EC2, then Kubernetes. A clean destroy-and-rebuild practice run before recording the demo video.

## Demo scope

Product listings, recommendations and a visible cart. Checkout is out of scope.
