# Currency service build notes

This Dockerfile builds the OpenTelemetry Demo Currency service from source files stored in `application/currency`. The Docker build context is that directory, so the build can run from a fresh FinComm clone without a separate OpenTelemetry Demo checkout.

The image has a builder stage that compiles the service and a smaller runtime stage that contains the installed runtime libraries and Currency executable. `OPENTELEMETRY_CPP_VERSION` selects the OpenTelemetry C++ library release used for the build. The container listens on port `7001` by default; Compose can override it with `CURRENCY_PORT`.

The service source and `LICENSE` are copied from the OpenTelemetry Demo project (Apache-2.0). Source files retain their original copyright and license headers. The build still downloads the pinned C++ dependency, so building the image requires network access.
