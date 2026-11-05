# Contract: object-storage

A private, versioned, encrypted bucket. The same inputs and outputs on every cloud.

## Inputs (every cloud)
| Name | Type | Meaning |
|---|---|---|
| `name` | string | Name prefix |
| `environment` | string | `dev`, `stage` or `prod` |
| `name_suffix` | string | Short unique suffix (names are global) |
| `kms_key_arn` | string, optional | Customer-managed key; otherwise provider-managed encryption |
| `noncurrent_version_expiry_days` | number | Days to keep old versions |
| `force_destroy` | bool | Allow deleting a non-empty bucket (dev only) |
| `tags` | map(string) | Cost and ownership tags |

## Outputs (every cloud)
| Name | Meaning |
|---|---|
| `bucket_name` | Name of the bucket |
| `bucket_arn` | Identifier for use in access policies |

## Rules
- No public access, ever. There is no input to allow it.
- Versioning on; encrypted at rest; plain-HTTP requests denied.
- Access logging and replication are targets, not part of the default.
