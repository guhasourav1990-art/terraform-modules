# Versioning and release policy

A module library is a product. Its users trust it only if upgrades are predictable.

## Semantic versions

| Change | Bump | Example |
|---|---|---|
| Fix a bug, no interface change | PATCH `v0.1.1` | Correct a lifecycle rule |
| Add an optional input or an output | MINOR `v0.2.0` | `database` gets `backup_retention_days` |
| Remove or rename an input or output | MAJOR `v1.0.0` | Rename `subnet_ids` |
| A change that makes a plan **replace** a resource | MAJOR | Changing a bucket's naming |
| Provider constraint raised past what callers use | MAJOR | `aws >= 6` |

While the library is `v0.x`, a MINOR bump may break callers. Stable guarantees start at `v1.0.0`.

## How a release is made

```mermaid
flowchart LR
    PR["Pull request<br/>with changes"] --> CI["fmt · validate · tests · security scan"]
    CI --> REV{"Review<br/>interface change? plan replacement?"}
    REV --> MRG["Merge to main"]
    MRG --> TAG["Tag vX.Y.Z"]
    TAG --> NOTES["Release notes<br/>upgrade steps"]
    NOTES --> ADOPT["Teams bump ?ref= in their own PR"]
```

## Upgrading as a consumer

1. Read the release notes between your version and the new one.
2. Change `?ref=` in a branch.
3. `terraform init -upgrade`, then `terraform plan`.
4. If the plan **replaces** anything, stop and read why before merging.
5. Roll through dev, stage, then prod, as for any change.

## Rules for maintainers

- A tag is **immutable**. A mistake gets a new tag, never a moved one.
- Every module keeps tests with a mocked cloud for the behaviour it promises.
- A deprecation is announced one MINOR release before a removal.
- Never put environment names or account ids inside a module.
