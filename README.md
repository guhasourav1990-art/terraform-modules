# terraform-modules

A cloud-portable Terraform module library: **one contract per capability, one implementation per cloud.** Teams pull only the cloud and the modules they need.

Companion to [platform-architecture](../platform-architecture) (layer 1, Infrastructure as Code). Original, generalized work; nothing here reproduces any organisation's internal code.

## Principle

Terraform has no truly cloud-agnostic resource. Portability therefore lives in the **contract**, not the resource: every implementation of a capability takes the same inputs, returns the same outputs and applies the same tags/labels. See [ADR 0001](docs/adr/0001-contract-first-multi-cloud-modules.md).

```
contracts/            what a capability must accept and return (cloud-neutral)
modules/
  aws/                primary: implemented first
  azure/              second
  gcp/                last
```

## Status

| Capability | Contract | AWS | Azure | GCP |
|---|---|---|---|---|
| network | ✅ draft | ✅ validated + 7 mocked tests | 🎯 | 🎯 |
| kubernetes-cluster | ✅ draft | ✅ validated + 6 mocked tests | 🎯 | 🎯 |
| identity-federation (CI to cloud) | ✅ draft | ✅ validated + 5 mocked tests | 🎯 | 🎯 |
| secrets | ✅ draft | ✅ validated + 5 mocked tests | 🎯 | 🎯 |
| baseline (account/subscription/project) | 🎯 | 🎯 | 🎯 | 🎯 |

✅ = exists and passes `terraform fmt`, `validate` and `checkov`. 🎯 = planned. Nothing is claimed as applied to real infrastructure.

## Using a module

```hcl
module "network" {
  source = "git::https://example.invalid/terraform-modules.git//modules/aws/network?ref=v0.1.0"
  # inputs follow contracts/network.md
}
```

Pin a version tag; never track a branch.

## Local checks

```
terraform fmt -check -recursive
terraform -chdir=modules/aws/network init -backend=false && terraform -chdir=modules/aws/network validate
for m in network identity-federation secrets kubernetes-cluster; do
  terraform -chdir=modules/aws/$m init -backend=false && terraform -chdir=modules/aws/$m test
done
checkov -d modules/aws
```
