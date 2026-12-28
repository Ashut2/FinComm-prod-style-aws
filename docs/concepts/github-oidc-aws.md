# GitHub Actions to AWS with OIDC

**OpenID Connect (OIDC)** lets a workflow prove who it is and get temporary AWS credentials. No AWS access key is stored in GitHub.

**Status:** applied in AWS (6 resources added, including the earlier EC2 role and deployer policy). The workflow's AWS and ECR login steps passed on 28 Dec. Pushing an image from the workflow is the next step.

## The story: a visitor at a secure office

| In the story | Real thing |
|---|---|
| GitHub prints an ID card: "I am a run from this repo, on this branch" | A signed token (JWT) for the workflow run |
| The guard trusts cards printed by GitHub | IAM OIDC provider |
| The guard checks **whose** card it is | Trust policy on the role |
| A visitor pass that expires | Temporary credentials (1 hour by default) |
| The doors the pass opens | Permissions policy on the role |

## The process

1. The workflow asks GitHub for a token (`permissions: id-token: write`).
2. `configure-aws-credentials` sends it to AWS (`sts:AssumeRoleWithWebIdentity`).
3. AWS checks the provider, then the trust policy conditions.
4. If they match, AWS returns temporary credentials.
5. `amazon-ecr-login` uses them to log Docker in to ECR.

## Trust policy vs permissions policy

| Policy | Question | Here |
|---|---|---|
| Trust | Who may use this role? | This repo, `main` branch only |
| Permissions | What may they do? | Get an ECR login token; push to `fincomm/cart` |

`ecr:GetAuthorizationToken` needs `*` because a login is not tied to one repository. The push actions are limited to the cart repository (**least privilege**).

## What we built ([`terraform/iam/github_oidc.tf`](../../terraform/iam/github_oidc.tf))

| Resource | Job |
|---|---|
| `aws_iam_openid_connect_provider.github` | Trust GitHub's tokens. URL `https://token.actions.githubusercontent.com`, audience `sts.amazonaws.com` |
| `aws_iam_role.github_ci` | The role the workflow assumes |
| `aws_iam_role_policy.github_push` | Permission to push to the cart repository |

One AWS account can hold only one OIDC provider per URL.

### The two conditions

| Claim | Means | Value |
|---|---|---|
| `aud` | Who the card is meant for | `sts.amazonaws.com` |
| `sub` | Which repo and branch | see below |

The `sub` format depends on when the repository was created ([GitHub changelog](https://blog.github.com/changelog/2026-04-23-immutable-subject-claims-for-github-actions-oidc-tokens/)):

| Repository | Format |
|---|---|
| Created before 15 July 2026 | `repo:OWNER/REPO:ref:refs/heads/BRANCH` |
| Created, renamed or transferred after | `repo:OWNER@OWNER_ID/REPO@REPO_ID:ref:refs/heads/BRANCH` |

This repository uses the second. The numbers stop someone who later takes over an old name from using the role.

### Terraform pointers

`TYPE.NAME.ATTRIBUTE` for a `resource`, `data.TYPE.NAME.ATTRIBUTE` for a `data` source. A pointer also sets the order: the trust policy needs the provider's ARN, so Terraform creates the provider first.

## The workflow side ([`build.yaml`](../../.github/workflows/build.yaml))

- `permissions`: `id-token: write` to get the token, `contents: read` for checkout.
- The role ARN is the repository secret `AWS_ROLE_ARN`, because it contains the account ID and this repo is public.
- `mask-aws-account-id: true`, since the account ID is not masked by default.

## Mistakes I made

| Mistake | Why it is dangerous |
|---|---|
| `sts.amazon.com` instead of `sts.amazonaws.com` | `plan` accepts it; login would fail |
| `token.action.githubuserconnect.com`, later `token.action.` (missing `s`) | Same |
| Owner and repository IDs swapped | Same |

**`terraform plan` checks syntax and references, not whether your strings are right.**

## Interview answer

> "My pipeline uses OIDC, so no AWS keys are stored in GitHub. AWS trusts GitHub's token, and the role's trust policy allows only my repository's main branch. The role can push to one ECR repository, and the credentials expire."

## Recall (answer without looking; repeat in 1, 3 and 7 days)

1. What do you not store in GitHub when you use OIDC?
2. What is the difference between the trust policy and the permissions policy?
3. Which claim restricts the repo and branch?
4. A workflow on a `docs` branch uses this role. What happens?
5. Why is one permission allowed on `*`?

<details><summary>Answers</summary>

1. An access key ID and secret access key.
2. Trust: who may use the role. Permissions: what it can do.
3. `sub`.
4. AWS refuses to issue credentials, so the login step fails: only `main` matches.
5. An ECR login token is not tied to a repository.

</details>

## Read more

| Source | Look for |
|---|---|
| [GitHub: OpenID Connect](https://docs.github.com/en/actions/concepts/security/openid-connect) | The idea, and why it beats stored secrets |
| [GitHub: OIDC in AWS](https://docs.github.com/en/actions/how-tos/secure-your-work/security-harden-deployments/oidc-in-aws) | Provider URL, audience, trust policy |
| [GitHub: OIDC reference](https://docs.github.com/actions/reference/openid-connect-reference) | The `sub` claim |
| [freeCodeCamp walkthrough](https://www.freecodecamp.org/news/how-to-set-up-openid-connect-oidc-in-github-actions-for-aws/) | Beginner explanation (link checked, not reviewed) |
| [AWS Security Blog](https://aws.amazon.com/blogs/security/use-iam-roles-to-connect-github-actions-to-actions-in-aws/) | The trust policy |
| [configure-aws-credentials](https://github.com/aws-actions/configure-aws-credentials) | OIDC section |
| [ECR: push permissions](https://docs.aws.amazon.com/AmazonECR/latest/userguide/image-push-iam.html) | The actions needed to push |
| [Terraform: references](https://developer.hashicorp.com/terraform/language/expressions/references) | Resources and data sources |
