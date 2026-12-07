###########
# STAGE 1 #
###########

FROM mcr.microsoft.com/dotnet/sdk:10.0 AS builder
# starts from an image that already has the .NET build tools, and names this stage builder so stage 2 can copy from it


WORKDIR /app
# sets the working directory with folder named /app

COPY ./src/cart ./
# copies the application/cart/src/cart into /app

COPY ./pb/ ./pb/
# copies application/cart/pb (the contract between services) into /app/pb

RUN dotnet publish ./src/cart.csproj -r linux-musl-x64 -o /cart 
# it downloads dependencies + compile + put the result into /cart

###########
# STAGE 2 #
###########

FROM mcr.microsoft.com/dotnet/runtime-deps:10.0-alpine
# starts a fresh, small image that can run the program but has no compiler; only this stage ends up in the final image

WORKDIR /app
# sets the working directory with folder named /app

COPY --from=builder /cart ./
# copies the finished program from /cart in the builder stage into /app

EXPOSE 7070
# notes that the app listens on port 7070; it does not open or publish the port

ENTRYPOINT ["./cart"]
# runs the cart program when the container starts
