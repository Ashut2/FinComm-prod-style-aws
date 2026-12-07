# Facts learned: currency fix and cart service

Noted: 2026-12-07. Related: [dotnet-restore-vs-publish.md](dotnet-restore-vs-publish.md).

## Compose env vars and debugging (checked)

- `CURRENCY_ADDR=currency: "7001"` is valid YAML but wrong: it creates a variable named `CURRENCY_ADDR=currency`. Correct: `CURRENCY_ADDR: "currency:7001"`.
- `docker compose config` shows what Compose actually parsed. Valid syntax does not mean correct meaning.
- A distroless image has no shell. `docker debug <container>` attaches a toolbox so you can run `printenv`.
- Proof of the fix: `/api/products?currencyCode=EUR` returned 200 with EUR prices.

## Choosing images

- Language first, then version: `cart.csproj` says `net10.0`, so use the .NET 10 images.
- SDK image (`dotnet/sdk:10.0`) has the compiler and builds. `dotnet/runtime-deps:10.0-alpine` only runs the finished program.
- `mcr.microsoft.com` is Microsoft's image registry.

## Dockerfile

- The `WORKDIR` name is a free choice (`/app`, `/usr/src/app`).
- The left side of `COPY` is relative to the build context (`application/cart`). The right side is inside the image.
- `-r linux-musl-x64` means Linux, musl C library (Alpine), Intel/AMD 64-bit.
- `EXPOSE` documents a port. It does not publish it.
- `application/cart` mirrors the upstream layout (`src/cart/`, `pb/`), so upstream `COPY` paths work unchanged.

## Cart service

- Written in C# (.NET). Stores carts in Valkey, an in-memory key-value store forked from Redis.
- `VALKEY_ADDR` is required: without it the app prints `VALKEY_ADDR environment variable is required.` and exits (with exit code 0, so the code alone does not show a failure).
- Port 7070 (`CART_PORT` in the upstream `.env`). The frontend reaches it through `CART_ADDR`.
- The code comes from the OpenTelemetry demo (Apache-2.0). Keep the LICENSE file with it.

## Tested once, on a trial Dockerfile

- Two-stage build succeeded and the image was 120 MB. Not the final image, so it is not in the impact log.

## Not yet verified

- Update: add and read of a cart item worked with Valkey and without flagd (the feature-flag service). Emptying the cart and the browser flow are not tested. See [sl-006](../scratch-logs/sl-006.md).

## Recall

1. Why did the frontend get no `CURRENCY_ADDR`?
2. Why can't you `docker exec ... sh` into a distroless container?
3. SDK image vs runtime image: what is each for?
