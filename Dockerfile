# Платформа разметки Acmenra: один процесс uvicorn, данные и база — в томе /data.
#   docker build -t acmenra-data .
#   docker run -p 8000:8000 -v acmenra-data:/data -e ACMENRA_COOKIE_SECURE=1 acmenra-data
# ACMENRA_COOKIE_SECURE=1 — только за HTTPS; без сертификата вход не будет держаться.
FROM ghcr.io/astral-sh/uv:python3.12-bookworm-slim

WORKDIR /app
ENV UV_COMPILE_BYTECODE=1 UV_LINK_MODE=copy ACMENRA_DATA_DIR=/data

COPY pyproject.toml uv.lock .python-version ./
RUN uv sync --frozen --no-dev --no-install-project

COPY app ./app
# только назначение админа; демо-скрипт с известным паролем в образ не кладём
COPY scripts/admin.py ./scripts/admin.py

VOLUME /data
EXPOSE 8000
CMD ["uv", "run", "--no-sync", "uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000", "--proxy-headers"]
