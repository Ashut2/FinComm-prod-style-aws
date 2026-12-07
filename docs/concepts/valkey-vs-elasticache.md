# Valkey in a container vs Amazon ElastiCache

Noted: 2026-12-08.

## The key point

It is not "ElastiCache instead of Valkey". **Valkey is the database software. ElastiCache is an AWS service that runs it for you.** ElastiCache supports Valkey, Redis OSS and Memcached, so the cart code would keep working in principle; the address (and security settings such as TLS) would change.

Same idea as installing Postgres yourself vs using Amazon RDS.

## What ElastiCache does for you

- Provisions the hardware, monitors it, replaces failed nodes and patches the software.
- With Multi-AZ, keeps a copy (replica) in another Availability Zone and promotes it if the primary fails. The app keeps using the same endpoint.
- Comes as serverless (no nodes to manage) or node-based (you choose node type and count).

## What it does not do

- It does not guarantee zero data loss by default. Standard replication is asynchronous, so a failover can lose a small amount of recent writes.
- It costs money while it exists.

## Which one, and when

| | Valkey container (this project) | ElastiCache |
|---|---|---|
| Good for | Local development, demos | Production on AWS |
| Failover, patching | My job | AWS's job |
| Cost | No extra service | Billed by AWS |

Running Valkey yourself in production is also possible (for example on Kubernetes with persistent volumes and replicas). The trade-off is your team's time against the AWS bill.

**Decision for FinComm:** keep the container. ElastiCache is not deployed and not in scope.

## What I tested (throwaway container, no volume)

- `docker restart`: the saved value was still there.
- Remove the container and start a new one: the value was gone.
- Not tested: crash or forced kill. Not tested: ElastiCache itself.

## Sources

- [What is ElastiCache](https://docs.aws.amazon.com/AmazonElastiCache/latest/dg/WhatIs.html)
- [Minimizing downtime with Multi-AZ](https://docs.aws.amazon.com/AmazonElastiCache/latest/dg/AutoFailover.html)

## Recall

1. What is the difference between Valkey and ElastiCache?
2. Why can a failover still lose data?
3. When would you not pay for ElastiCache?
