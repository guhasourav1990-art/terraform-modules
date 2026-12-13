# terraform-modules

A cloud-portable Terraform module library: **one contract per capability, one implementation per cloud.** Teams pull only the cloud and the modules they need.

Companion to [gitops-apps](https://github.com/guhasourav1990-art/gitops-apps) (delivery), [infra-live](https://github.com/guhasourav1990-art/infra-live) (platform live stacks). Original, generalized work; nothing here reproduces any organisation's internal code.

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
| network | ✅ written | ✅ ran in CI: validate + 7 mocked tests | 🎯 | 🎯 |
| kubernetes-cluster | ✅ written | ✅ ran in CI: validate + 6 mocked tests | 🎯 | 🎯 |
| identity-federation (CI to cloud) | ✅ written | ✅ ran in CI: validate + 5 mocked tests | 🎯 | 🎯 |
| secrets | ✅ written | ✅ ran in CI: validate + 5 mocked tests | 🎯 | 🎯 |
| object-storage | ✅ written | ✅ ran in CI: validate + 6 mocked tests | 🎯 | 🎯 |
| container-registry | ✅ written | ✅ ran in CI: validate + 7 mocked tests | 🎯 | 🎯 |
| queue | ✅ written | ✅ ran in CI: validate + 4 mocked tests | 🎯 | 🎯 |
| database (PostgreSQL) | ✅ written | ✅ ran in CI: validate + 8 mocked tests | 🎯 | 🎯 |
| baseline (account/subscription/project) | 🎯 | 🎯 | 🎯 | 🎯 |

✅ = exists and passes `terraform fmt`, `validate`, `terraform test` (mocked provider) and `checkov`; fmt, validate and tests run on every pull request in the [ci workflow](https://github.com/guhasourav1990-art/terraform-modules/actions/workflows/ci.yml). 🎯 = planned. Nothing is claimed as applied to real infrastructure.

## Using a module

Product teams do not copy these modules. They call them from their own infrastructure repo and **pin a release tag**. A complete, runnable consumer is in [`example-product`](https://github.com/guhasourav1990-art/example-product).

```hcl
module "uploads" {
  source = "git::https://github.com/YOUR_ORG/terraform-modules.git//modules/aws/object-storage?ref=v0.1.0"
  # inputs follow contracts/object-storage.md
}
```

Pin a version tag; never track a branch. The double slash (`//`) selects the module folder inside the repository; `?ref=` selects the release.

## Versions and releases

| Rule | Detail |
|---|---|
| Releases are immutable tags `vMAJOR.MINOR.PATCH` | A tag is never moved or deleted |
| PATCH | Bug fix, no input or output change |
| MINOR | New optional input or output, backwards compatible |
| MAJOR | Removed or renamed input or output, or a change that replaces a resource |
| Consumers upgrade on purpose | They bump `?ref=` in a pull request and read the plan |
| Every release has notes | What changed, and whether a plan will show replacement |

Full policy: [docs/versioning.md](docs/versioning.md).

## Who uses it

| Consumer | Uses it for |
|---|---|
| [`infra-live`](https://github.com/guhasourav1990-art/infra-live) | The platform's own stacks: platform EKS (hub) and registry per environment |
| [`example-product`](https://github.com/guhasourav1990-art/example-product) | A product team's infrastructure, end to end |

## Local checks

```
terraform fmt -check -recursive
for m in modules/aws/*/; do
  terraform -chdir="$m" init -backend=false && terraform -chdir="$m" validate && terraform -chdir="$m" test
done
checkov -d modules/aws
```
