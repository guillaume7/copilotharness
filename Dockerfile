FROM golang:1.24-bookworm AS github-mcp-builder

ENV CGO_ENABLED=0

RUN GOBIN=/out go install github.com/github/github-mcp-server/cmd/github-mcp-server@latest

FROM node:22-bookworm-slim

ARG TARGETARCH

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    WORKSPACE=/workspace \
    COPILOT_HOME=/home/copilot \
    COPILOT_CONFIG_DIR=/home/copilot/.copilot \
    LIGHTPANDA_HOST=0.0.0.0 \
    LIGHTPANDA_PORT=9222 \
    LIGHTPANDA_DISABLE_TELEMETRY=true \
    WEB_UI_HOST=0.0.0.0 \
    WEB_UI_PORT=3000 \
    PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1 \
    PATH=/home/copilot/.local/bin:/usr/local/bin:/usr/local/sbin:/usr/sbin:/usr/bin:/sbin:/bin

RUN apt-get update && apt-get install -y --no-install-recommends \
    bash \
    bat \
    build-essential \
    ca-certificates \
    curl \
    fd-find \
    fzf \
    git \
    golang-go \
    iproute2 \
    jq \
    locales \
    lsof \
    openssh-client \
    postgresql-client \
    libpq-dev \
    procps \
    python3 \
    python3-pip \
    python3-venv \
    ripgrep \
    sqlite3 \
    strace \
    sudo \
    tini \
    tmux \
    tree \
    unzip \
    wget \
    xz-utils \
    zip \
    && rm -rf /var/lib/apt/lists/*

RUN ln -sf /usr/bin/batcat /usr/local/bin/bat && \
    ln -sf /usr/bin/fdfind /usr/local/bin/fd

RUN curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
      | dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg 2>/dev/null && \
    chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg && \
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
      > /etc/apt/sources.list.d/github-cli.list && \
    apt-get update && apt-get install -y --no-install-recommends gh && \
    rm -rf /var/lib/apt/lists/*

RUN usermod -l copilot -d /home/copilot -m node && \
    groupmod -n copilot node && \
    echo "copilot ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/copilot && \
    chmod 0440 /etc/sudoers.d/copilot && \
    install -d -o copilot -g copilot /workspace /home/copilot/.copilot /home/copilot/.cache

RUN case "${TARGETARCH}" in \
      amd64) ttyd_arch="x86_64" ;; \
      arm64) ttyd_arch="aarch64" ;; \
      *) echo "Unsupported TARGETARCH for ttyd: ${TARGETARCH}" >&2; exit 1 ;; \
    esac && \
    curl -fsSL "https://github.com/tsl0922/ttyd/releases/latest/download/ttyd.${ttyd_arch}" \
      -o /usr/local/bin/ttyd && \
    chmod 0755 /usr/local/bin/ttyd

RUN case "${TARGETARCH}" in \
      amd64) lightpanda_arch="x86_64-linux" ;; \
      arm64) lightpanda_arch="aarch64-linux" ;; \
      *) echo "Unsupported TARGETARCH: ${TARGETARCH}" >&2; exit 1 ;; \
    esac && \
    curl -fsSL "https://github.com/lightpanda-io/browser/releases/download/nightly/lightpanda-${lightpanda_arch}" \
      -o /usr/local/bin/lightpanda && \
    chmod 0755 /usr/local/bin/lightpanda

COPY --from=github-mcp-builder /out/github-mcp-server /usr/local/bin/github-mcp-server

RUN npm install -g \
      @github/copilot \
      @playwright/mcp \
      create-vite \
      esbuild \
      eslint \
      pnpm \
      prettier \
      tsx \
      typescript \
      vite

USER copilot
WORKDIR /workspace

RUN curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | bash

RUN printf '\nexport PATH="$HOME/.local/bin:$PATH"\nexport NVM_DIR="$HOME/.nvm"\n[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"\n' >> /home/copilot/.bashrc

USER root

COPY config /usr/local/share/copilot-station/config
COPY .github /usr/local/share/copilot-station/harness/.github
COPY scripts /usr/local/bin

RUN chmod 0755 \
    /usr/local/bin/bootstrap.sh \
    /usr/local/bin/copilot-shell.sh \
    /usr/local/bin/entrypoint.sh \
    /usr/local/bin/install-harness.sh \
    /usr/local/bin/start-lightpanda.sh \
    /usr/local/bin/start-web-ui.sh && \
    ln -sf /usr/local/bin/install-harness.sh /usr/local/bin/init-harness

EXPOSE 3000 9222

WORKDIR /workspace

ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/entrypoint.sh"]
