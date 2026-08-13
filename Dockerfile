FROM python:3.12-slim

ARG KUBECTL_VERSION=v1.33.0
ARG HELM_VERSION=v3.18.0
ARG ARGO_VERSION=v3.7.1
ARG UV_VERSION=0.8.9

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy

# Install basic OS utilities
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        bash \
        git \
        curl \
        ca-certificates \
        tar \
        gzip && \
    rm -rf /var/lib/apt/lists/*

# Install uv package manager
RUN pip install --no-cache-dir "uv==${UV_VERSION}"

WORKDIR /workspace

# Copy dependency files and install dependencies
COPY pyproject.toml uv.lock ./
RUN uv sync --locked --no-dev

# Install kubectl
RUN curl -fsSL "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/amd64/kubectl" -o /usr/local/bin/kubectl && \
    chmod +x /usr/local/bin/kubectl

# Install Helm
RUN curl -fsSL "https://get.helm.sh/helm-${HELM_VERSION}-linux-amd64.tar.gz" -o /tmp/helm.tar.gz && \
    tar -xzf /tmp/helm.tar.gz -C /tmp && \
    mv /tmp/linux-amd64/helm /usr/local/bin/helm && \
    chmod +x /usr/local/bin/helm && \
    rm -rf /tmp/helm.tar.gz /tmp/linux-amd64

# Install Argo CLI
RUN curl -fsSL "https://github.com/argoproj/argo-workflows/releases/download/${ARGO_VERSION}/argo-linux-amd64.gz" -o /tmp/argo.gz && \
    gunzip /tmp/argo.gz && \
    mv /tmp/argo /usr/local/bin/argo && \
    chmod +x /usr/local/bin/argo

# Copy verification script
COPY scripts/verify-tools.sh /usr/local/bin/verify-tools
RUN chmod +x /usr/local/bin/verify-tools

ENV PATH="/workspace/.venv/bin:${PATH}"

CMD ["pytest", "--version"]