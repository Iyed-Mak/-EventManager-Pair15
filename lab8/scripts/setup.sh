#!/usr/bin/env bash
set -euo pipefail

# Task 1 - Pre-lab environment setup (run on your laptop)
# 1) Pull lightweight images
docker pull postgres:15-alpine
docker pull nginx:alpine

# 2) Install testing & automation libraries
python3 -m pip install --upgrade pip
python3 -m pip install -r requirements.txt
# or (as in lab sheet): pip install ansible selenium pytest-selenium ansible-lint

# 3) Verify installed tools
terraform -version || true
ansible --version || true
pytest --version || true
python3 -m selenium --version 2>/dev/null || true

echo "Setup commands completed (verify output above)."
