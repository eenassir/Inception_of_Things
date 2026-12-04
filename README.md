# Inception of Things: AI-Orchestrated Infrastructure Lab

[![Vagrant](https://img.shields.io/badge/Vagrant-Provisioning-1563FF?logo=vagrant)](https://www.vagrantup.com/)
[![Kubernetes](https://img.shields.io/badge/Kubernetes-Orchestration-326CE5?logo=kubernetes&logoColor=white)](https://kubernetes.io/)
[![Argo CD](https://img.shields.io/badge/Argo_CD-GitOps-EF7B4D?logo=argo&logoColor=white)](https://argo-cd.readthedocs.io/)

A reproducible laboratory for **AI-assisted infrastructure orchestration**. This project combines declarative configuration, automated provisioning, Kubernetes scheduling, and GitOps reconciliation to show how an intelligent system can manage infrastructure through desired state rather than manual operations.

> **Note:** The repository is a 42 School DevOps project. It does not contain an AI model or autonomous agent implementation. It provides the provisioning, deployment, and reconciliation layer that an AI orchestration agent could control through scripts and Kubernetes APIs.

## Vision

An orchestration workflow is only effective when infrastructure is reproducible and state is observable.

```text
AI Agent / Operator
        |
        | desired state
        v
Declarative Configuration
  - Vagrantfiles
  - Kubernetes manifests
  - Argo CD applications
        |
        v
Provisioning & Execution
  - Vagrant virtual machines
  - K3s / K3d clusters
  - Kubernetes workloads
        |
        v
Continuous Reconciliation
  - Scheduling
  - Service discovery
  - Argo CD self-healing
```

The repository demonstrates this pipeline across three progressive environments:

| Phase | Orchestration Layer | Infrastructure | Outcome |
|---|---|---|---|
| `p1` | VM provisioning | Vagrant + K3s | A server and worker join one cluster |
| `p2` | Workload orchestration | K3s + Kubernetes | Applications are routed and scaled declaratively |
| `p3` | AI-ready GitOps control plane | K3d + Argo CD | Git becomes the source of desired state |

## Architecture

```text
┌─────────────────────────────────────────────────────────────┐
│                     AI Orchestration Intent                 │
│       Provisions • Deploys • Monitors • Self-Heals          │
└────────────────────────────┬────────────────────────────────┘
                             │
              ┌──────────────▼──────────────┐
              │  Declarative Configuration  │
              │ Vagrant • YAML • Shell • Git│
              └──────────────┬──────────────┘
                             │
        ┌────────────────────┼────────────────────┐
        │                    │                    │
┌───────▼───────┐   ┌────────▼────────┐  ┌────────▼────────┐
│  VM Provision │   │ Cluster Runtime │  │ GitOps Control  │
│  Vagrant      │   │ K3s / K3d      │  │ Argo CD         │
└───────┬───────┘   └────────┬────────┘  └────────┬────────┘
        │                    │                    │
        └────────────────────▼────────────────────┘
                         Reconciled State
```

## Repository Structure

```text
.
├── p1/
│   ├── Vagrantfile
│   └── scripts/
│       ├── server.sh
│       └── worker.sh
├── p2/
│   ├── Vagrantfile
│   ├── confs/
│   │   ├── app1.yaml
│   │   ├── app2.yaml
│   │   ├── app3.yaml
│   │   └── ingress.yaml
│   └── scripts/
│       └── server.sh
└── p3/
    ├── confs/
    │   └── argocd-app.yml
    └── scripts/
        ├── install.sh
        └── setup.sh
```

## Phase 1 — Provision the Compute Plane

`p1` uses Vagrant to provision one K3s server and one K3s worker:

| Node | IP | Role |
|---|---|---|
| `eenassirS` | `192.168.56.110` | K3s server |
| `eenassirSW` | `192.168.56.111` | K3s worker |

The server installs K3s and exports the cluster token. The worker consumes that token and joins the cluster. The shared Vagrant folder transfers cluster credentials without embedding secrets in source code.

```bash
cd p1
vagrant up
vagrant ssh eenassirS
sudo kubectl get nodes
```

## Phase 2 — Orchestrate the Workloads

`p2` adds a declarative application layer:

- `app1` runs one replica
- `app2` runs three replicas
- `app3` provides the default route
- Ingress rules route requests by hostname

| Host | Destination |
|---|---|
| `app1.com` | `app1` |
| `app2.com` | `app2` |
| Any other host | `app3` |

```bash
cd p2
vagrant up
```

Add the virtual machine address to the host machine:

```text
192.168.56.110 app1.com
192.168.56.110 app2.com
```

Inspect the orchestrated state:

```bash
vagrant ssh
sudo kubectl get nodes,deployments,replicasets,pods,services,ingress -A
```

## Phase 3 — Connect the GitOps Control Plane

`p3` creates a local K3d cluster and installs Argo CD. Argo CD continuously compares Git state with the cluster state and reconciles differences.

The configured application:

- Tracks `https://github.com/eenassir/eenassir-iot`
- Uses the `manifests` directory
- Deploys to the `dev` namespace
- Prunes removed resources
- Restores manually changed resources

```bash
cd p3
sudo bash scripts/install.sh
newgrp docker
bash scripts/setup.sh
```

## How an AI Agent Could Operate This Stack

This repository establishes the foundations for an agent-driven orchestration workflow:

1. **Observe** cluster nodes, pods, services, and Argo CD applications.
2. **Reason** about capacity, failures, configuration drift, and desired scale.
3. **Plan** a Kubernetes or Git change.
4. **Act** by updating a manifest or creating a pull request.
5. **Verify** deployment health and reconciliation status.
6. **Recover** by rolling back or restoring the desired Git state.

A future agent should issue Kubernetes commands and Git changes through auditable interfaces rather than modifying running nodes directly.

## Key Operations

### Cluster operations

```bash
kubectl get nodes
kubectl get pods -A
kubectl get deployments -A
kubectl get services -A
kubectl get ingress -A
```

### Argo CD operations

```bash
kubectl get applications -n argocd
kubectl get pods -n argocd
kubectl port-forward svc/argocd-server -n argocd 8080:443
```

Open `https://localhost:8080` after starting the port forward.

### K3d operations

```bash
k3d cluster list
k3d cluster start iot-cluster
k3d cluster stop iot-cluster
k3d cluster delete iot-cluster
```

### Vagrant lifecycle

```bash
vagrant status
vagrant up
vagrant halt
vagrant destroy -f
```

## Cleanup

```bash
# Remove the Vagrant environments
cd p1 && vagrant destroy -f
cd ../p2 && vagrant destroy -f

# Remove the K3d environment
k3d cluster delete iot-cluster
```

## Requirements

- Linux host
- VirtualBox
- Vagrant
- Docker
- `kubectl`
- K3d
- Internet access

## Concepts Demonstrated

- Infrastructure-as-code
- Declarative desired state
- Multi-node Kubernetes clusters
- Service discovery and ingress routing
- Horizontal application scaling
- GitOps reconciliation
- Automated provisioning
- Drift detection and self-healing
- AI-ready infrastructure interfaces

## Author

[@eenassir](https://github.com/eenassir)

## License

This repository is an implementation of a 42 School educational project.
