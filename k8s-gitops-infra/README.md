# Kubernetes GitOps Infrastructure

This repository contains a complete, production-grade template for a GitOps-managed Kubernetes infrastructure running on generic Virtual Machines. 

## Architecture Overview

**1. Cluster Provisioning:**
The base Kubernetes cluster is provisioned on VMs using [Kubespray](https://github.com/kubernetes-sigs/kubespray), standardizing OS configurations, container runtimes (containerd), networking (Calico/Cilium), and Kubernetes control plane setups.

**2. Core Workload Management (GitOps):**
Application deployments and cluster configurations are managed by [ArgoCD](https://argo-cd.readthedocs.io/). We follow the **App of Apps** pattern, where a root application manages all other applications in the cluster.

**3. Secret Management:**
Secrets are handled securely using the [External Secrets Operator (ESO)](https://external-secrets.io/). Standard Kubernetes Secrets are never committed to this repository. Instead, ESO fetches them dynamically from a Vault-compatible backend.

**4. Standardization with Helm:**
To prevent YAML duplication and enforce best practices:
- **`charts/namespace-baseline/`**: Standardizes everything needed to onboard a new namespace (RBAC, Quotas, Default Network Policies).
- **`charts/app-template/`**: Provides a reusable microservice template (Deployments, Services, HPA, environment variables).

---

## 🚀 Getting Started

### 1. Bootstrapping the Cluster
Before GitOps takes over, you must provision the base cluster.
See the `infra/` directory for Kubespray configurations.
```bash
cd infra/scripts
./deploy-cluster.sh
```

### 2. Installing ArgoCD
Once your cluster is running, install ArgoCD and load the "Root App".
```bash
kubectl create namespace argocd
kubectl apply -n argocd -f clusters/prod/argocd/install.yaml

# Apply the Root App! This will sync the rest of the repository.
kubectl apply -f clusters/prod/argocd/root-app.yaml
```

### 3. Adding a New Namespace
To add a new environment/namespace (e.g., `analytics`):
1. In `clusters/prod/namespaces/`, duplicate an existing folder like `payments` or create a new `analytics` directory.
2. Configure the `analytics/baseline/values.yaml` with quotas and RBAC rules.
3. The Root App will automatically detect this via the ApplicationSet or ArgoCD conventions, create the namespace, and apply the baseline configurations.

### 4. Deploying a New Service
To deploy a new application into your `analytics` namespace:
1. Create `clusters/prod/namespaces/analytics/apps/my-new-app/values.yaml`.
2. Configure your image, ports, and environment variables utilizing the `app-template` chart schema.
3. Commit and push. ArgoCD will deploy the service.

### 5. Managing Secrets
Never commit base64 encoded secrets! 
1. Store your secret in your Vault.
2. Create an `ExternalSecret` definition using the `app-template` values, or add it standalone in the namespace files (see `secrets/` for examples).
3. The External Secrets Operator will pull it and mount it as a standard K8s Secret into your pod securely.
