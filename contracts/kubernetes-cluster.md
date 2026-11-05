# Contract: kubernetes-cluster

A managed Kubernetes cluster with a private API endpoint and one node pool.

## Inputs (every cloud)
| Name | Type | Meaning |
|---|---|---|
| `name` | string | Cluster name prefix |
| `environment` | string | `dev`, `stage` or `prod` |
| `private_subnet_ids` | list(string) | Subnets for the control plane and nodes |
| `kubernetes_version` | string | Minor version, for example `1.31` |
| `node_min` / `node_max` / `node_desired` | number | Node pool size |
| `tags` | map(string) | Cost and ownership tags |

## Outputs (every cloud)
| Name | Meaning |
|---|---|
| `cluster_name` | Cluster name |
| `cluster_endpoint` | API endpoint |
| `workload_identity_issuer` | Issuer URL used to give pods cloud roles |

## Rules
- API endpoint is private by default.
- Control-plane logging and secret encryption are on.
- Nodes are managed; upgrades are a version change plus a plan.
