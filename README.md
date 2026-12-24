# FinComm-prod-style-aws

FinCommerce - Production-Style E-Commerce Platform on AWS

## Problem

Build and operate a production-style e-commerce platform on AWS, demonstrating
Infrastructure as Code, containerization, Kubernetes orchestration, CI/CD,
observability, and incident response - as a hands-on portfolio project, not
a tutorial reproduction.

## Results so far (measured, see [`docs/impact/impact-log.md`](docs/impact/impact-log.md))

| What | Result |
|---|---|
| Container image size, single-stage vs multi-stage on `scratch` | 1.35 GB -> 33.1 MB (about 40x smaller) |
| Docker rebuild after a one-line code edit, bad vs good instruction order | 55.0 s vs 28.06 s; fully cached rebuild 3.76 s |
| All 7 services from nothing with one command (21 Dec) | 10.553 s (one run, images already built; excludes build and pull time) |

> At the two-service milestone (25 Oct): one command brings up my Go service and Postgres in about 7 seconds, with data on a volume and a healthcheck so the app waits for the database.

## What is built

- **AWS, as code (Terraform):** VPC, public subnet, Internet Gateway, route table, security group and an EC2 instance, with remote state in S3. An IAM layer is planned and plan-checked, not applied.
- **Containers (Docker + Compose, runs locally):** 7 services: `frontend` (Next.js), `product_catalog` (Go), `recommendation` (Python), `cart` (.NET), `currency` (upstream image), PostgreSQL 18 and Valkey. Product list and recommendations were checked in the browser.
- **Registry (Terraform + ECR):** four repositories with immutable tags and scan on push; one image each pushed for `frontend`, `product-catalog`, `recommendation` and `cart`, tagged with the commit SHA.
- **CI (GitHub Actions):** a first workflow builds the `cart` image on every push. It does not log in to AWS or push yet.
- **Not yet:** no containers run on AWS; no Kubernetes or observability.

Known gaps: `--wait` can return before the frontend answers, product images are missing (no image service in the stack), and checkout is out of scope.

## Quick start (local containers)

```bash
cp docker/.env.example docker/.env      # then fill in the values
cd docker && docker compose up -d --build --wait
```

Then open <http://localhost:8080>.

Run the recommendation-to-catalog smoke check from the repository root with the recommendation Python virtual environment and generated modules available:

```bash
python -m venv application/recommendation/venv
application/recommendation/venv/Scripts/python.exe -m pip install grpcio protobuf
PYTHONPATH=application/recommendation application/recommendation/venv/Scripts/python.exe scripts/recommendation/verify_recommendation.py
```

Stop the stack from `docker/` with `docker compose down` (add `-v` to also delete the database volume).

## Architecture

See [`architecture/architecture.md`](architecture/architecture.md) for the diagrams and [`docs/concepts/mental-model.md`](docs/concepts/mental-model.md) for how the pieces link.

See [`docs/project-plan.md`](docs/project-plan.md) for current status and next steps.

navigate to `/docs/adr` for Architecture Decision reports

Terraform projects, each with its own S3-backed state file:
- `terraform/ec2_app/` - EC2 instance provisioned via a reusable module
- `terraform/vpc_foundations/` - VPC networking layer (public tier only)
- `terraform/ECR/` - container image repositories
- `terraform/iam/` - deployer policy and EC2 app role (planned, not applied)

The first two are wired together: `ec2_app` reads `vpc_foundations` outputs
(`public_subnet_id`, `app_sg_id`) via `terraform_remote_state`, so the EC2
instance launches into the custom VPC.

## Tech Stack

- **IaC:** Terraform (`hashicorp/aws` provider v6.58.0)
- **Cloud:** AWS (EC2, VPC, S3, ECR)
- **Containers:** Docker (multi-stage builds), Docker Compose (healthchecks, named volume)
- **App layer:** services from the OpenTelemetry demo (Next.js, Go, Python, .NET), PostgreSQL 18, Valkey
- **CI:** GitHub Actions
- **State management:** S3 remote backend with versioning enabled, separate
  state keys per project
- **Environment:** Git Bash (MINGW64) on Windows

## Current Status

**Terraform foundations + networking**

- [x] Terraform fundamentals: resources, variables, outputs, data sources
- [x] Reusable module built (`modules/ec2-instances/`)
- [x] Three-layer validation understood: provider-level, schema-level,
      remote API-level (documented in troubleshooting notes)
- [x] State drift behavior tested and understood
- [x] Remote backend (S3) configured and state migrated
- [ ] DynamoDB state locking — not yet implemented
- [x] VPC + public subnet + Internet Gateway + route table (public tier only)
- [ ] Private subnet + NAT Gateway — not yet built
- [x] EC2 instance connected to custom VPC (via remote state outputs)
- [x] Security group applied (SSH from my IP, HTTP open); NACLs - theory only

**Containers (Docker block): in progress**

- [x] Single-stage Dockerfile, layer-cache and volume experiments, container networking
- [x] Multi-stage build on `scratch` (1.35 GB -> 33.1 MB), verified with a gRPC client
- [x] Docker Compose: Postgres + product catalog + recommendation; database healthcheck gates product-catalog startup
- [x] Frontend added to the Compose stack
- [x] Complete stack verified from a clean start with one Compose command
- [x] Images pushed to a registry (ECR)
- [ ] Build `currency` from source and add the image service

**CI/CD: started**

- [x] Workflow file that builds the `cart` image on every push
- [ ] AWS login with OIDC, then push to ECR

**Next: Kubernetes and observability - not started**

## How to Run

**EC2 instance (via module):**
```bash
cd terraform/ec2_app
terraform init
terraform plan
terraform apply
```

**VPC foundations:**
```bash
cd terraform/vpc_foundations
terraform init
terraform plan
terraform apply
```

**ECR repositories:**
```bash
cd terraform/ECR
terraform init
terraform plan
terraform apply
```

These destroy cleanly with `terraform destroy`. The EC2 instance has an idle
cost, so it is torn down after each test. VPC-layer resources (VPC, subnets,
route tables, IGW) carry none. ECR charges for stored images while the
repositories exist.

## What I Learned

- Terraform validates config in layers: provider-level and schema-level
  errors surface at `plan`, but remote API-level errors (like an invalid
  `instance_type`) only appear at `apply`, since Terraform can't validate
  every possible AWS-side value locally.
- Terraform state stores the *entire* resource as AWS reports it — not
  just the fields you configured. This is what makes drift detection
  possible.
- A module folder must never contain its own `provider` block, `.terraform/`,
  or state — those belong at the root only, or the module silently becomes
  an independent Terraform project.
- Migrating a backend requires care: `-migrate-state` preserves existing
  state, while `-reconfigure` starts fresh and can silently orphan tracked
  resources if used carelessly.
- AWS reserves 5 IP addresses *within each individual subnet* (network,
  router, DNS, future-use, broadcast) — this reservation resets per subnet,
  it doesn't consume address space cumulatively across a VPC's subnet range.
