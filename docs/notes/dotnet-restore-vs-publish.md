# `dotnet restore` vs `dotnet publish` (Dockerfile caveat)

Noted: 2026-12-07, while writing the cart Dockerfile.

## The point

`dotnet publish` runs `dotnet restore` itself before it builds ("implicit restore").
So a Dockerfile with only `publish` still gets its dependencies.

```
dotnet publish = restore (download dependencies) + compile + put the result in a folder
```

## The caveat

- `--no-restore` turns the implicit restore off. Use it only if an earlier step already ran `dotnet restore`. Without one, the build should fail because the dependencies are missing.
- Upstream restores once, then its test and publish steps reuse that download, which is why its publish line has `--no-restore`.
- With one combined step, any code edit makes Docker rerun the whole `RUN`, so dependencies are downloaded again. Copying the project files and restoring *before* copying the source lets Docker cache the download (see `docs/concepts/docker-layer-caching.md`).

## How sure am I

- Tested: a build with `publish` only (no `restore` line) succeeded on `sdk:10.0`.
- Documented: [dotnet publish](https://learn.microsoft.com/en-us/dotnet/core/tools/dotnet-publish), section "Implicit restore".
- Not tested: the `--no-restore` failure, and the caching split for this service.

## Recall (answer without looking, after 1, 3 and 7 days)

1. Why does `publish` work without a `restore` line?
2. What happens with `publish --no-restore` and no earlier `restore`? Why?
3. Why would you split `restore` and `publish` into two `RUN` steps?
