# Hiring Test Internship Wiremind

Small Flask web server with one route, containerized and deployed on GKE.

**Live URL:** `http://34.141.131.169/hello?firstname=John&lastname=Doe`

Missing `firstname` or `lastname` returns `400`. `/healthz` is used by the probes.

## Repository layout

```
.
├── Dockerfile
├── .dockerignore
├── flake.nix / flake.lock   # dev shell + deploy script
├── k8s.yaml                 # Deployment + Service (LoadBalancer)
└── webserver
    ├── app.py
    └── requirements.txt
```

## Run locally

```bash
nix develop
cd webserver
gunicorn --bind 127.0.0.1:8080 app:app
```

## Deploy

Prerequisites: `gcloud auth login`, then `gcloud config set project <PROJECT_ID>`.
From the repo root:

```bash
nix run .#deploy        # Cloud Build -> Artifact Registry -> kubectl apply
nix run .#deploy -- v2  # same, with a custom image tag
```

The script creates the Artifact Registry repository if needed, builds and pushes
the image, substitutes it into `k8s.yaml`, applies it and waits for the rollout.

Get the public IP:

```bash
kubectl get svc webserver
```

## Key choices

- **Image:** `python:3.14-slim`, dependencies installed before the code (layer
  cache), non-root user (UID 10001).
- **Runtime:** gunicorn rather than Flask's dev server; `--worker-tmp-dir /dev/shm`
  because the root filesystem is read-only.
- **Kubernetes:** 2 replicas, readiness/liveness probes, requests and memory limit,
  `readOnlyRootFilesystem`; `LoadBalancer` Service (80 -> 8080).

## Limitations

- Plain HTTP on a raw IP (no Ingress or TLS), as allowed by the brief.
- Image tag is set by hand; CI would tag by commit hash.than baked into the image; TLS handled by an Ingress rather than by the container.
