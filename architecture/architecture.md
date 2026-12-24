# FinComm Architecture (v1)

AWS diagram: solid = deployed via Terraform, dashed = planned (see `docs/adr/20260830-ADR_nat-gateway.md`). The container stack further down runs locally.

```mermaid
flowchart TB
    user([Internet user])
    me([Me - admin])

    subgraph aws["AWS Region: ap-south-1"]
        s3[("S3: Terraform remote state<br/>fincomm-tfstate-ashu2026")]
        ecr[("ECR: 4 image repositories<br/>fincomm/*")]

        subgraph vpc["VPC 10.0.0.0/16"]
            igw{{Internet Gateway}}
            rt["Public route table<br/>0.0.0.0/0 to IGW"]

            subgraph az["AZ ap-south-1a"]
                subgraph pub["Public subnet 10.0.1.0/24"]
                    sg["Security group fincomm-app-sg<br/>SSH 22 from my /32<br/>HTTP 80 from anywhere"]
                    ec2["EC2 app_server<br/>t3.micro, key fincomm-app-key"]
                    nat["NAT Gateway (planned)"]
                end
                priv["Private subnet (planned)<br/>DB / backend tier"]
            end
        end
    end

    user -- "HTTP 80" --> igw
    me -- "SSH 22" --> igw
    me -- "docker push" --> ecr
    igw --> rt
    rt --> sg
    sg --> ec2
    priv -. "outbound only" .-> nat
    nat -.-> igw

    style nat stroke-dasharray: 5 5
    style priv stroke-dasharray: 5 5
```

## Container stack (local, Docker Compose)

This runs on my laptop, not on AWS yet. One command (`docker compose up -d --wait`) creates the network, the volume and all 7 containers.

```mermaid
flowchart LR
    browser([Browser]) -- "localhost:8080" --> fe

    subgraph compose["Compose project 'docker' (network docker_default)"]
        fe["frontend<br/>Next.js :8080"]
        app["product_catalog<br/>Go :3550"]
        rec["recommendation<br/>Python :9001"]
        cur["currency :7001<br/>upstream image"]
        cart["cart<br/>.NET :7070"]
        vk[("valkey-cart :6379")]
        db[("db: postgres:18")]
        vol[("named volume docker_db<br/>/var/lib/postgresql")]
        init["init.sql in docker-entrypoint-initdb.d<br/>(runs only when the volume is empty)"]
    end

    fe --> app
    fe --> rec
    fe --> cur
    fe --> cart
    rec --> app
    cart -- "starts after Valkey is healthy" --> vk
    app -- "db:5432, starts after db is healthy" --> db
    db --- vol
    init -.-> db
```

| Piece | Why it is built this way |
|---|---|
| Multi-stage build on `scratch` | Compile in a large Go image, ship only the static binary: 1.35 GB -> 33.1 MB |
| Service name `db` as the host | Compose gives each service a DNS name on its network; no IP addresses in config |
| Named volume | Database data survives container removal; `down -v` deletes it on purpose |
| `healthcheck` + `depends_on: service_healthy` | "Started" is not "ready": the app waits until Postgres accepts connections (see `docs/scratch-logs/sl-004.md`) |
| No host port on `db` | The app reaches it over the Compose network; host port 5432 is already used by a native Postgres |

Open items: push images to ECR from CI, run the containers on AWS, then Kubernetes.

## Terraform mapping
| Diagram box | Resource | File |
|---|---|---|
| VPC | `aws_vpc.main` | `terraform/vpc_foundations/main.tf` |
| Public subnet | `aws_subnet.public` | same |
| Internet Gateway | `aws_internet_gateway.main` | same |
| Route table + association | `aws_route_table.public`, `aws_route_table_association.public` | same |
| Security group + rules | `aws_security_group.app_sg` + ingress/egress rules | `security_groups.tf` |
| EC2 | module `ec2-instances` | `terraform/ec2_app/` |
| ECR repositories | `aws_ecr_repository.service` | `terraform/ECR/main.tf` |
| Remote state | S3 backend; EC2 project reads VPC outputs via `terraform_remote_state` | both projects |

## Two-project flow
`vpc_foundations` applies first and exports `public_subnet_id` and `app_sg_id`. `ec2_app` reads those outputs and launches the EC2 instance into that subnet and SG.
