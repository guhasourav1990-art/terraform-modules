# Contract: network

A private network with public and private tiers across multiple zones.

## Inputs (every cloud)
| Name | Type | Meaning |
|---|---|---|
| `name` | string | Network name prefix |
| `environment` | string | `dev`, `stage` or `prod` |
| `cidr` | string | Address space for the whole network |
| `zone_count` | number | Number of zones to spread across (2 or 3) |
| `tags` | map(string) | Cost and ownership tags, applied to everything |

## Outputs (every cloud)
| Name | Meaning |
|---|---|
| `network_id` | Identifier of the network |
| `public_subnet_ids` | Subnets with internet-facing routes |
| `private_subnet_ids` | Subnets with no inbound internet route |

## Rules
- Private tier is the default for workloads.
- Flow/diagnostic logging is on by default.
- Cloud-specific options are separate, clearly named optional inputs.
