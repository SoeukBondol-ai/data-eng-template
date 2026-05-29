FROM python:3.11-slim

RUN apt-get update && apt-get install -y \
    openjdk-17-jdk-headless \
    curl \
    git \
    make \
    && rm -rf /var/lib/apt/lists/*

ENV JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
ENV PATH="${JAVA_HOME}/bin:${PATH}"

# Install uv
COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /usr/local/bin/

WORKDIR /workspace

# Copy dependency files first for layer caching
COPY pyproject.toml uv.lock* ./

# Install all dependencies (including dev) into the project venv
RUN uv sync --frozen

ENV PATH="/workspace/.venv/bin:${PATH}"
ENV VIRTUAL_ENV="/workspace/.venv"
