FROM golang:1.27-trixie@sha256:0927a69e8e51ee2a7c8a9eebd81faf0dc9b363f3192a7e84f8c9b41635565f3c

WORKDIR /app

ENV HOME=/app
ENV PLAYWRIGHT_BROWSERS_PATH=/app/.cache

RUN apt-get update && apt-get install -y --no-install-recommends xvfb=2:21.1.16-1.3+deb13u4 && rm -rf /var/lib/apt/lists/* && \
  useradd --uid 65532 -m -d /app --shell /bin/bash nonroot && \
  mkdir -p /tmp/.X11-unix && chmod 1777 /tmp/.X11-unix

COPY go.mod go.mod
RUN bash -c "go run github.com/mxschmitt/playwright-go/cmd/playwright@\$(awk '/mxschmitt\/playwright-go/ {print \$2}' go.mod) install chromium --with-deps && rm go.mod"

COPY lidl-coupons lidl-coupons
COPY entrypoint.sh entrypoint.sh
RUN mkdir -p /app/playwright-data && chown -R 65532:65532 /app && chmod +x /app/entrypoint.sh

VOLUME /app/playwright-data

USER 65532:65532
ENTRYPOINT ["/app/entrypoint.sh"]
