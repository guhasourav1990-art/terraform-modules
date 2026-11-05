# Contract: queue

A work queue with a dead-letter queue, so failed messages are kept and visible instead of lost or retried forever.

## Inputs (every cloud)
| Name | Type | Meaning |
|---|---|---|
| `name` | string | Queue name prefix |
| `environment` | string | `dev`, `stage` or `prod` |
| `max_receive_count` | number | Attempts before a message goes to the dead-letter queue |
| `visibility_timeout_seconds` | number | Time a received message is hidden |
| `message_retention_seconds` | number | How long messages are kept |
| `tags` | map(string) | Cost and ownership tags |

## Outputs (every cloud)
| Name | Meaning |
|---|---|
| `queue_url` | Address producers and consumers use |
| `queue_arn` | Identifier for access policies |
| `dead_letter_queue_arn` | Identifier of the dead-letter queue (alert on it) |

## Rules
- Always encrypted at rest.
- Always has a dead-letter queue; there is no way to turn it off.
- An alarm on the dead-letter queue belongs in the product's observability setup.
