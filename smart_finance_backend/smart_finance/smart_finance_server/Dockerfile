# Build from the project root with:
# docker build -f smart_finance_server/Dockerfile .

# Build stage
FROM dart:3.12.2 AS build

# Create a minimal workspace that preserves locked server dependency versions.
WORKDIR /app
COPY pubspec.lock .
COPY smart_finance_server smart_finance_server
RUN printf '%s\n' \
  'name: _' \
  'environment:' \
  '  sdk: ^3.8.0' \
  'workspace:' \
  '  - smart_finance_server' \
  > pubspec.yaml
RUN dart pub get

# Compile the server executable.
WORKDIR /app/smart_finance_server
RUN dart compile exe bin/main.dart -o bin/server

# Add a fallback for the copy of possibly missing directories.
RUN mkdir -p config web migrations

# Passwords are supplied by Docker Compose environment variables at runtime.
RUN rm -f config/passwords.yaml

# Final stage
FROM alpine:latest
WORKDIR /app

# Dart SecureSocket uses the operating system trust store for Gmail TLS.
RUN apk add --no-cache ca-certificates

# Environment variables
ENV runmode=production
ENV serverid=default
ENV logging=normal
ENV role=monolith

# Copy runtime dependencies
COPY --from=build /runtime/ /

# Copy compiled server executable
COPY --from=build /app/smart_finance_server/bin/server server

# Copy configuration files and resources
COPY --from=build /app/smart_finance_server/config/ config/
# The container uses Docker service names instead of host-machine ports.
COPY --from=build /app/smart_finance_server/config/docker.yaml config/development.yaml
COPY --from=build /app/smart_finance_server/web/ web/
COPY --from=build /app/smart_finance_server/migrations/ migrations/

# This file is required to enable the endpoint log filter in Insights.
COPY --from=build /app/smart_finance_server/lib/src/generated/protocol.yaml lib/src/generated/protocol.yaml

# Expose ports
EXPOSE 8080
EXPOSE 8081
EXPOSE 8082

# Define the entrypoint command
ENTRYPOINT ["./server"]
CMD ["--mode=production", "--server-id=default", "--logging=normal", "--role=monolith"]
