# Lab 8 - Event Manager (Enterprise DevOps & E2E)

This folder contains the Lab 8 deliverables:
- FastAPI backend migrated from SQLite to PostgreSQL
- PostgreSQL Kubernetes manifests with PVC + Secret
- Multi-page HTML frontend (`frontend/public/`)
- Nginx reverse-proxy config
- Ansible playbooks for Nginx deployment and DB seeding
- Terraform IaC modules for Postgres / backend / frontend
- Pytest + Selenium headless E2E test

## Quick local layout
- `app/` - FastAPI application (PostgreSQL via SQLAlchemy)
- `modules/` - Terraform modules (postgres/backend/frontend)
- `frontend/public/` - multi-page UI
- `playbooks/` - Ansible automation
- `static/nginx.conf` - reverse proxy/static host config
- `tests/` - Selenium E2E tests

## Task mapping
- Task 1: `scripts/setup.sh` (or commands in this README)
- Task 2: `app/database.py`, `app/main.py`, `app/models.py`, `modules/postgres/*`, `k8s/*`
- Task 3: `frontend/public/*.html`
- Task 4: `playbooks/*.yml`, `static/nginx.conf`, `inventory.ini`
- Task 5: `tests/test_e2e_selenium.py`, `pytest.ini`

> Note: This was prepared on a single machine. IPs/usernames in `inventory.ini` and `static/nginx.conf` are placeholders for the 2-laptop lab setup (Laptop A = backend/db, Laptop B = frontend/nginx).

## GitHub Actions (lab-aligned)

- `.github/workflows/e2e.yml` — **Lab 8 E2E workflow** (self-hosted runner, as required). It installs Python deps and runs:
  - `pytest -m e2e tests/test_e2e_selenium.py --base-url $E2E_BASE_URL`
  - Intended for **Laptop B** self-hosted runner where Nginx/frontend + backend are already running.
  - Optional repo Variables: `E2E_BASE_URL` (default `http://localhost`), `E2E_BROWSER` (`chrome`/`firefox`).
- `.github/workflows/ci.yml` — CI validation on GitHub-hosted runners (Python syntax/pytest collection, Terraform fmt+validate, Ansible syntax check). This does **not** replace the self-hosted Selenium E2E requirement.

## Push to GitHub (manual, from this machine)

```bash
cd Lab8_EventManager
git init
git add .
git commit -m "Add Lab 8 Event Manager solution (Postgres PVC, Ansible, Terraform, Selenium E2E)"
git branch -M main
git remote add origin <YOUR_GITHUB_REPO_URL>
git push -u origin main
```

For the E2E workflow to pass on GitHub Actions, register Laptop B as a **self-hosted runner** for the repo and make sure the app is reachable at `E2E_BASE_URL` (default `http://localhost`).
