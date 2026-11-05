# Contract: container-registry

Private image repositories with immutable tags, scan on push and automatic clean-up.

## Inputs (every cloud)
| Name | Type | Meaning |
|---|---|---|
| `name` | string | Prefix for repository names |
| `environment` | string | `dev`, `stage` or `prod` |
| `repositories` | list(string) | One repository per image |
| `keep_last_images` | number | Images kept per repository |
| `tags` | map(string) | Cost and ownership tags |

## Outputs (every cloud)
| Name | Meaning |
|---|---|
| `repository_urls` | Map of image name to push/pull URL |
| `repository_arns` | Map of image name to identifier for access policies |

## Rules
- Tags cannot be overwritten, so a released version never changes.
- Every pushed image is scanned.
- Promotion by image digest is a target (see the platform architecture).
