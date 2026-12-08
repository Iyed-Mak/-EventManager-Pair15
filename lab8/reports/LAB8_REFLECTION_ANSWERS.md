# Lab 8 — Student Review & Reflection Answers

## Question 1 (PVC Volume Management)
**How is the PersistentVolumeClaim (PVC) volume managed throughout the container and deployment lifecycles? What happens to the underlying stored database data if the PostgreSQL pod crashes, is deleted, or is updated during a CI/CD pipeline run?**

A PVC is a Kubernetes storage claim that binds to a PersistentVolume (PV) and provides stable storage independent of a specific pod. In this lab, `postgres-pvc` (1Gi, `ReadWriteOnce`) is mounted into the PostgreSQL container at `/var/lib/postgresql/data` (see `modules/postgres/main.tf` / `k8s/postgres-pvc.yaml`).

Lifecycle behavior:
- **Pod creation/start:** Kubernetes mounts the bound volume to the pod's container. PostgreSQL reads/writes its data directory on that volume.
- **Pod crash/restart:** The pod is replaced, but the PVC (and bound PV data) remains. The new pod mounts the same claim and PostgreSQL continues with existing data.
- **Pod deletion:** Deleting the pod/deployment does **not** delete the PVC by default. Data remains on the PVC.
- **Rolling update / CI-CD redeploy:** Kubernetes creates a new pod (new container image/config) and, after startup, mounts the same PVC. Data persists across updates as long as the PVC is not deleted and the schema/storage layout remains compatible.
- **PVC deletion:** Only when the PVC (and underlying PV reclaim policy/lifecycle) is deleted/reclaimed is the stored data removed. This is why PVCs are used for stateful services like databases.

## Question 2 (IaC vs. Config Management)
**Why do we use Terraform HCL to declare the PostgreSQL pod, Secret, and PVC instead of creating them with Ansible?**

Terraform is the right tool for **infrastructure provisioning/declaration** (desired state of resources): PVC, Secret, Deployment, Service. It provides a declarative model, state tracking, plan/apply previews (`terraform plan`), dependency graphing, idempotent reconciliation, and drift detection for infrastructure objects.

Ansible is better for **configuration management** and procedural/host-level automation (install Nginx, copy config files, run seed scripts, manage firewall rules). While Ansible can create Kubernetes resources, Terraform gives clearer lifecycle management for IaC resources in this lab. In short: **Terraform declares/provisions infra; Ansible configures systems and performs operational tasks**.

## Question 3 (Reverse Proxy & Networking)
**How does deploying Nginx as a reverse proxy eliminate Cross-Origin Resource Sharing (CORS) security issues between the HTML frontend and FastAPI backend?**

CORS is a **browser** restriction enforced when frontend JavaScript running on one origin (scheme+host+port) calls an API on a different origin. If the HTML page is served from `http://laptop-b` and calls `http://laptop-a:8000` directly, the browser treats it as cross-origin and requires CORS headers/preflight approval.

By placing Nginx in front:
- The browser loads the frontend from Nginx (e.g. `http://laptop-b/`).
- Frontend calls relative same-origin paths like `/events/` and `/participants/`.
- Nginx proxies those requests to FastAPI (`http://laptop-a-ip:8000/...`) server-to-server.
- The browser sees only one origin, so no CORS preflight/block occurs.

This simplifies frontend config and centralizes routing/TLS/security controls. (CORS can still be configured on FastAPI as defense-in-depth, but the proxy removes the cross-origin browser boundary.)

## Question 4 (Test Automation Integration)
**How does combining `pytest` with Selenium allow us to validate the complete multi-tier user lifecycle across the network?**

Pytest provides the test framework (fixtures, assertions, test discovery, CI reporting), while Selenium WebDriver automates a real browser session (opening pages, filling forms, clicking buttons, waiting for redirects/DOM updates).

Together, `tests/test_e2e_selenium.py` validates the full stack end-to-end:
1. Browser loads frontend page from Nginx (`index.html`, title/header checks).
2. User workflow is automated on `create-event.html` (input + submit).
3. Frontend sends HTTP request through Nginx proxy (`/events/`) to FastAPI.
4. FastAPI persists the event in PostgreSQL (SQLAlchemy/Postgres).
5. Browser is redirected to `event-details.html`, which fetches the created record and renders it.

The final assertions (URL redirect + rendered title/location/banner) prove the UI, proxy, API, and database all worked together across the network, not just isolated unit components.
