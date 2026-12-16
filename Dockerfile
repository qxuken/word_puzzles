FROM rust:1.99.1-alpine AS backend-builder

RUN apk update && apk upgrade
RUN apk add --no-cache musl-dev

WORKDIR /app
COPY Cargo.toml Cargo.lock ./
COPY web/ web/
COPY words/ words/

RUN cargo build --package web --release --locked

# ---

FROM alpine:latest

ENV RUST_LOG=info
ENV APPLICATION_MODE=production
ENV APPLICATION_HOST=0.0.0.0
ENV APPLICATION_PORT=8080

COPY --from=backend-builder /app/target/release/web /backend/web

EXPOSE 8080

CMD ["/backend/web"]
