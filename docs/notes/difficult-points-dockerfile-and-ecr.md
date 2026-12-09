# Things I found hard: Dockerfiles and ECR

Noted: 2026-12-10. Related: [dotnet-restore-vs-publish.md](dotnet-restore-vs-publish.md), [cart-and-currency-facts.md](cart-and-currency-facts.md).

## Writing a Dockerfile for a language I don't know

Starting from the upstream file is fine, as long as I can explain each line. Ask:

1. What language and version? (`cart.csproj` says `net10.0`)
2. What does the build need copied in?
3. Which image builds it (SDK), and which only runs it (runtime)?
4. What port, what env vars, what other services does it need?

Two stages: build the program, then copy only the program into a small image.

## Pushing an image to ECR (parcel and locker)

ECR is a locker room. A repository is my own locker. The order is: **log in, build, label, push.**

- The login key comes from `aws ecr get-login-password` and lasts 12 hours.
- The label (tag) is the git commit SHA, so I know which code is in the image.
- Tags are `IMMUTABLE`, so pushing the same tag again is refused.
- Done once by hand. GitHub Actions can do it later (not built yet).

## What `terraform destroy` does to ECR

- `force_delete = true` means the repository is deleted even with images in it.
- Each Terraform folder is destroyed separately, so I can destroy `ec2_app` and keep `ECR`.
- If ECR is destroyed: `terraform apply`, then log in, build and push again.

## `for_each` and `moved` (not done yet, next session)

- `for_each` makes one resource for each name in a list.
- Changing a resource to `for_each` changes its address. A `moved` block tells Terraform it is the same object, so it is not destroyed and recreated.

## Recall (without looking: after 1, 3 and 7 days)

1. What are the four steps to push an image?
2. Why use the commit SHA as the tag instead of `latest`?
3. What happens to my images if I destroy the ECR folder?
4. What would happen without the `moved` block?
