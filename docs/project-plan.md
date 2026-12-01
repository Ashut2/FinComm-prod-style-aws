# FinComm — current status and next steps

**Updated: 2026-11-18**

This is the working roadmap for the Docker Compose milestone. It separates what has been checked from what remains. The target is a locally runnable, connected application stack first; AWS image publishing and Kubernetes follow the project block plan.

## Where we are now

- Terraform defines the VPC foundation and EC2 app infrastructure. IAM has been planned and checked, but not applied.
- Docker Compose defines PostgreSQL, `product_catalog`, `recommendation`, and `frontend`.
- The database healthcheck uses `pg_isready`; Compose waits for the database to be healthy before starting `product_catalog`.
- Recommendation uses `product_catalog:3550` to reach the catalog on the Compose network and publishes container port `9001` to host port `9550`.
- On 2026-11-10, the owner ran `scripts/recommendation/verify_recommendation.py` against the running local stack. The gRPC request returned five product IDs. Details are in [`sl-005.md`](scratch-logs/sl-005.md).
- The frontend image was built and started, but the product API returned HTTP 500. The latest reported frontend log was `Could not parse target name ""`, consistent with the missing Currency service address for non-USD price conversion.
- Currency source and build files have been copied into `application/currency`; the image has not yet been built and the service is not yet wired into Compose.
- Demo scope: product listings, recommendations, and adding products to a visible cart. Checkout is out of scope; the cart backend still needs to be added and connected.
- The containers are not deployed to AWS.

## What we are building toward

One command from `docker/` should build and start the full local application stack:

```bash
docker compose up -d --build --wait
```

The self-contained end-to-end path should be usable from a GitHub clone: the frontend calls product catalog, recommendation, Currency, and Cart services; product catalog reads PostgreSQL. Listings, recommendations, and adding items to the cart should work. Checkout is out of scope. Determine and include any Cart backend dependency from its source/config before wiring it in.

## Remaining work, in order

1. Wire the copied Currency service into Compose and pass its address to the frontend; rebuild and verify product listing requests without server errors.
2. Add and connect the Cart backend so a user can add products and see them in the cart. Checkout remains out of scope.
3. Verify the self-contained stack from a clean start with one Compose command, including product listings, recommendations, and the visible cart.
4. Create the ECR repository with Terraform and push the required image tagged with the Git SHA.
5. Break a network setting or environment variable, debug it without Claude, and record the investigation in a scratch log.
6. Complete the recall, gap review, gate score, and article tasks shown in the tracker before moving to Kubernetes.

## Completion check for the one-command stack goal

Mark the Compose full-stack goal complete after the frontend is included and the clean-start command brings up all required services with a working end-to-end request. The current recommendation smoke check is useful evidence for the backend link, but by itself it does not complete the full-stack goal.
