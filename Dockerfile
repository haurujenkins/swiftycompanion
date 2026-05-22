# ─── Build stage ────────────────────────────────────────────────────────────
FROM swift:5.9-jammy AS builder

WORKDIR /app
COPY Package.swift .
COPY Sources/ Sources/
COPY Tests/ Tests/

RUN swift build -c release --product swifty-companion

# ─── Runtime stage ───────────────────────────────────────────────────────────
FROM ubuntu:22.04

# Dépendances runtime de Swift
RUN apt-get update && apt-get install -y --no-install-recommends \
        libcurl4 \
        libxml2 \
        libc6 \
    && rm -rf /var/lib/apt/lists/*

COPY --from=builder /app/.build/release/swifty-companion /usr/local/bin/swifty-companion
COPY --from=builder /usr/lib/swift/linux/*.so* /usr/lib/swift/linux/

# Les credentials sont passés en variables d'environnement au runtime
# docker run -e CLIENT_ID=xxx -e CLIENT_SECRET=yyy swifty-companion <login>
ENTRYPOINT ["swifty-companion"]
