# Frontend Dockerfile, in plain English

The frontend source code lives in `application/frontend/`. This folder holds the Dockerfile that turns that source into a runnable frontend image.

## What the Dockerfile does

It uses three stages:

1. **`builder`** uses Node to install the project packages, copy the frontend files into the image, and run `npm run build`. This produces the optimized Next.js application.
2. **`deps`** installs only production packages. Development tools used to build the site are left behind.
3. **Final stage** uses a small Distroless Node image. It copies in the built site, static files, production packages, and OpenTelemetry instrumentation, then starts the Next.js server as the non-root user provided by that image.

The multiple stages keep the compilers and other build-only files out of the final runtime image.

## How Compose will use it

The build context is `../application/frontend`, relative to `docker/compose.yaml`. Think of the context as the folder Docker is allowed to copy files from. That is why the left side of each `COPY` instruction starts at the frontend folder's root, for example `COPY ./package.json package.json`.

Because the Dockerfile is stored separately, the Compose build entry needs to point from the context folder to this file:

```yaml
build:
  context: ../application/frontend
  dockerfile: ../../docker/frontend/Dockerfile
```

Compose resolves `dockerfile` relative to the build context. The context and Dockerfile paths are documented in the [Compose Build Specification](https://docs.docker.com/reference/compose-file/build/) under **`context`** and **`dockerfile`**. Docker's [Build context guide](https://docs.docker.com/build/concepts/context/) explains which files `COPY` can access.

## Port

`ARG FRONTEND_PORT=8080` gives the image build a default port number, and `EXPOSE` records that container port as image metadata. `EXPOSE` does not publish a port on the computer. Compose will publish it with a mapping such as `8080:8080`, and the running Next.js server needs `PORT=8080` in its container environment.

## Service addresses still to wire

`application/frontend/next.config.js` puts backend addresses into Next.js's `env` configuration. Next.js embeds those values when `npm run build` runs. The Dockerfile does not yet declare build arguments for `PRODUCT_CATALOG_ADDR` or `RECOMMENDATION_ADDR`; before building the image, add those arguments to the `builder` stage and pass the values from Compose's `build.args`. The values for this Compose network will be `product_catalog:3550` and `recommendation:9001`.

The running container should also receive those addresses as environment variables. That lets the server process read the same settings when it starts. The distinction between build-time values and container startup values is covered in the Next.js docs for [`next.config.js` `env`](https://nextjs.org/docs/pages/api-reference/config/next-config-js/env).

The Dockerfile builds and starts only the frontend. Compose is responsible for starting the frontend together with its backend services.
