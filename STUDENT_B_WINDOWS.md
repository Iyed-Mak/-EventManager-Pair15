# Lab 7 — Student B (Frontend) runbook for Windows

Use this on Laptop B. Student A's backend is already running and reachable at
`http://192.168.100.7:8000`.

## Repository

All Lab 7 work is on Student A's fork, because the upstream pair repository
is read-only for this account:

```text
https://github.com/Iyed-Mak/-EventManager-Pair15.git
```

The upstream pull request is https://github.com/ahmedhoussemeddine/-EventManager-Pair15/pull/2.

## 1. Install tools

Open **PowerShell as Administrator** and run:

```powershell
choco install terraform tfsec kubernetes-cli -y
terraform version
tfsec --version
```

Install Docker Desktop for Windows, open **Settings → Kubernetes**, tick
**Enable Kubernetes**, then **Apply & restart**. Verify:

```powershell
kubectl cluster-info
kubectl config current-context    # must print docker-desktop
```

If the context is different, fix it before continuing:

```powershell
kubectl config use-context docker-desktop
```

## 2. Clone the code

```powershell
git clone https://github.com/Iyed-Mak/-EventManager-Pair15.git
cd -EventManager-Pair15
git checkout main
git pull origin main
```

The `feature/iac-frontend` branch has already been merged into `main`.

## 3. Register the Windows runner

In the fork on GitHub, go to
**Settings → Actions → Runners → New self-hosted runner → Windows x64**.
Direct link: https://github.com/Iyed-Mak/-EventManager-Pair15/settings/actions/runners

The upstream `ahmedhoussemeddine/-EventManager-Pair15` repository will not show
these runners; use the fork above.
Copy the token shown there and run:

```powershell
mkdir C:\actions-runner-frontend
cd C:\actions-runner-frontend
Invoke-WebRequest -Uri https://github.com/actions/runner/releases/download/v2.338.2/actions-runner-win-x64-2.338.2.zip -OutFile runner.zip
Add-Type -AssemblyName System.IO.Compression.FileSystem
[System.IO.Compression.ZipFile]::ExtractToDirectory("$PWD\runner.zip", "$PWD")
.\config.cmd --url https://github.com/Iyed-Mak/-EventManager-Pair15.git --token FRONTEND_TOKEN --name iyed --labels frontend-server --unattended --replace
.\run.cmd
```

`self-hosted` and `windows` are added automatically by the runner. Keep the
terminal open, or install it as a service:

```powershell
.\svc.cmd install
.\svc.cmd start
```

## 4. Build and deploy the frontend

The fork already has these Actions secrets, so no Docker Hub login is needed:

- `BACKEND_IMAGE` = `eventmanager-backend:local`
- `FRONTEND_IMAGE` = `eventmanager-frontend:local`
- `LAPTOP_A_IP` = `192.168.100.7`

For a local run:

```powershell
cd C:\path\to\-EventManager-Pair15
docker build -t eventmanager-frontend:local -f frontend\dockerfile frontend

New-Item -ItemType Directory -Force "$env:USERPROFILE/.terraform-states" | Out-Null
terraform init -backend-config="path=$env:USERPROFILE/.terraform-states/eventmanager-pair15-frontend.tfstate"
terraform plan -target=module.frontend
terraform apply -auto-approve -target=module.frontend
tfsec .
```

Docker Desktop shares its daemon with Kubernetes, so the image is available
without an extra `kind load`.

## 5. Verify end to end

```powershell
kubectl get pods,svc,pvc
curl.exe http://192.168.100.7:8000/events/
```

Open **http://localhost** in the browser. Docker Desktop binds the
`frontend-service` LoadBalancer to `localhost:80`. If it does not respond:

```powershell
kubectl port-forward svc/frontend-service 8080:80
```

then open **http://localhost:8080**.

Create an event in the UI. On Laptop A, verify persistence:

```bash
kubectl exec deploy/backend-deployment -- python -c "import sqlite3; print(sqlite3.connect('/app/data/events.db').execute('select title from events').fetchall())"
```

If `curl http://192.168.100.7:8000/events/` fails on Laptop B, Student A must
restart the backend port-forward:

```bash
kubectl port-forward svc/backend-service 8000:8000 --address 0.0.0.0
```

## 6. GitOps reconciliation check

On Laptop B, change `frontend_replicas` in `variables.tf` to `3`, then:

```powershell
git add variables.tf
git commit -m "lab7: scale frontend to 3"
git push origin main
```

Watch the Actions tab on the fork. `lint-and-sec` runs on GitHub Cloud;
`deploy-backend` runs on Laptop A's `backend-server` runner and
`deploy-frontend` runs on this `frontend-server` runner.

## 7. Teardown

```powershell
terraform destroy -auto-approve -target=module.frontend
kubectl get pods,svc,pvc
```
