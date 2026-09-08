#!/usr/bin/env bash
# Idempotent Cloud Agent bootstrap for the Ideogram 4 inference repo.
set -euo pipefail

python3 -m pip install --upgrade pip

# Cloud Agent VMs have no GPU, so install the CPU build of torch. This keeps the
# install fast and lets imports, ruff, mypy, and the library's pure-Python logic
# run. Actual model inference (nf4/fp8 weights) additionally requires a CUDA GPU
# plus gated Hugging Face weights, which are not available in this VM.
python3 -m pip install "torch>=2.11" --index-url https://download.pytorch.org/whl/cpu

# Editable install of the ideogram4 package and its runtime dependencies
# (transformers, bitsandbytes, safetensors, huggingface_hub, pillow, ...).
python3 -m pip install -e .

# Dev tooling: pre-commit drives ruff (lint + format) and mypy. See
# docs/development.md. `install-hooks` pre-builds the hook environments so the
# first `pre-commit run` is fast. We intentionally do not run `pre-commit
# install` (which registers a .git/hooks/pre-commit shim) because Cloud Agent
# VMs set git `core.hooksPath` globally and pre-commit refuses to install over
# it. Run `pre-commit run --all-files` (or per-commit hooks) manually as needed.
python3 -m pip install pre-commit
python3 -m pre_commit install-hooks
