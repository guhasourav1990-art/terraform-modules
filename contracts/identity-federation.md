# Contract: identity-federation

Lets a CI system assume a cloud role with a short-lived token. No long-lived keys exist anywhere.

## Inputs (every cloud)
| Name | Type | Meaning |
|---|---|---|
| `name` | string | Role name prefix |
| `environment` | string | `dev`, `stage` or `prod` |
| `allowed_subjects` | list(string) | Exact CI identities allowed to assume the role (repository plus branch or environment) |
| `tags` | map(string) | Cost and ownership tags |

## Outputs (every cloud)
| Name | Meaning |
|---|---|
| `role_id` | Identifier the pipeline assumes |

## Rules
- Trust is scoped to explicit subjects; wildcards are rejected.
- A pull request from a fork or an unlisted branch cannot assume the role.
- Permissions are attached by the caller, never by the module.
