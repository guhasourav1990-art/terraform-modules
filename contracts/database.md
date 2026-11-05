# Contract: database

A managed PostgreSQL database in private subnets, reachable only from groups you name.

## Inputs (every cloud)
| Name | Type | Meaning |
|---|---|---|
| `name` | string | Identifier prefix |
| `environment` | string | `dev`, `stage` or `prod` |
| `vpc_id` | string | Network (from the `network` module) |
| `subnet_ids` | list(string) | Private subnets, at least two zones |
| `allowed_security_group_ids` | list(string) | Who may connect |
| `instance_class` | string | Size |
| `allocated_storage_gb` | number | Initial storage |
| `engine_version` | string | PostgreSQL version |
| `multi_az` | bool | Standby in a second zone (prod: true) |
| `backup_retention_days` | number | Backup window |
| `deletion_protection` | bool | Block deletion (prod: true) |
| `kms_key_arn` | string, optional | Customer-managed key; otherwise provider-managed |
| `tags` | map(string) | Cost and ownership tags |

## Outputs (every cloud)
| Name | Meaning |
|---|---|
| `endpoint` | Where applications connect |
| `security_group_id` | Network group of the database |
| `master_secret_arn` | Where the generated admin credentials live |

## Rules
- Never publicly reachable; encrypted at rest.
- The admin password is generated and held by the secret store. It never appears in code, state or Git.
- Prod sets multi-zone, deletion protection and a final snapshot.
