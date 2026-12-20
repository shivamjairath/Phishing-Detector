#!/usr/bin/env bash
set -euo pipefail

# Run the Phishing Detector Flask app in a reproducible env.
# Requires: uv (https://github.com/astral-sh/uv)

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"
cd "$PROJECT_DIR"

PY_VERSION="${PY_VERSION:-3.12}"
VENV_DIR="${VENV_DIR:-.venv312}"

if ! command -v uv >/dev/null 2>&1; then
  echo "Error: 'uv' is not installed. Install it first, then re-run."
  echo "See: https://github.com/astral-sh/uv"
  exit 1
fi

echo "==> Ensuring Python ${PY_VERSION} is available via uv"
uv python install "$PY_VERSION" >/dev/null

if [[ ! -d "$VENV_DIR" ]]; then
  echo "==> Creating virtual environment at ${VENV_DIR}"
  uv venv --python "$PY_VERSION" "$VENV_DIR"
fi

echo "==> Installing dependencies from requirements.txt"
uv pip install -r requirements.txt --python "${VENV_DIR}/bin/python"

echo "==> Starting app on http://localhost:5001"
exec "${VENV_DIR}/bin/python" app.py

