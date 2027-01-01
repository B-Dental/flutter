# Builds the web version and serves it with nginx on port 8080.
# BACKEND_URL is read when the container starts, not when the image is built.
FROM --platform=$BUILDPLATFORM ghcr.io/cirruslabs/flutter:3.35.7 AS build
WORKDIR /app
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get --enforce-lockfile
COPY . .
# No service worker: it would keep serving an old BACKEND_URL.
RUN flutter build web --release --no-pub --no-web-resources-cdn \
    --no-wasm-dry-run --pwa-strategy=none

FROM nginxinc/nginx-unprivileged:1.29-alpine
COPY docker/nginx.conf /etc/nginx/conf.d/default.conf
COPY --chmod=755 docker/backend-url.sh /docker-entrypoint.d/40-backend-url.sh
COPY --from=build /app/build/web /usr/share/nginx/html
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s \
    CMD wget -q -O /dev/null http://127.0.0.1:8080/ || exit 1
