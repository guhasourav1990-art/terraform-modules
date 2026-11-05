# Contract: secrets

Named secret containers encrypted with a customer-managed key. Values are never set by Terraform.

## Inputs (every cloud)
| Name | Type | Meaning |
|---|---|---|
| `name` | string | Prefix for secret names |
| `environment` | string | `dev`, `stage` or `prod` |
| `secret_names` | list(string) | Secrets to create (empty containers) |
| `tags` | map(string) | Cost and ownership tags |

## Outputs (every cloud)
| Name | Meaning |
|---|---|
| `secret_ids` | Map of secret name to identifier |
| `key_id` | Identifier of the encryption key |

## Rules
- Values are written out of band, so they never reach state or Git.
- Encryption key rotation is on.
- Automated secret rotation is a target, not yet part of the module.
