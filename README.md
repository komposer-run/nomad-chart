# Nomad Helm Chart

A Helm chart for deploying HashiCorp Nomad on Kubernetes. Includes Consul as a dependency for service discovery.

## Prerequisites

- Kubernetes 1.24+
- Helm 3.0+

## Installation

```bash
helm install nomad oci://ghcr.io/komposer-run/nomad-chart --version v0.2.0 --namespace nomad-system --create-namespace
```

## Accessing the UI

After installation, port-forward to access the dashboards:

```bash
# Nomad UI
kubectl port-forward svc/nomad 4646:4646 -n nomad-system

# Consul UI
kubectl port-forward svc/consul-ui 8500:80 -n nomad-system
```

Then visit http://localhost:4646 for Nomad or http://localhost:8500 for Consul.

## Configuration

See `helm/values.yaml` for available configuration options. Common overrides:

```bash
helm install nomad oci://ghcr.io/komposer-run/nomad-chart \
  --version v0.2.0 \
  --namespace nomad-system \
  --create-namespace \
  --set replicaCount=1 \
  --set server.bootstrapExpect=1
```

## Uninstall

```bash
helm uninstall nomad --namespace nomad-system
```
