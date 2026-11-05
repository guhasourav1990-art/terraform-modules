# ADR 0001: Contract-first modules, one folder per cloud

- **Status:** Accepted
- **Deciders:** Platform owner
- **Last reviewed:** 2026-11-05

## Context
Teams run on AWS mostly, Azure next, GCP later. A single "agnostic" module that switches on a cloud variable would be a tangle of conditionals, hard to test and impossible to version per cloud.

## Decision drivers
- Adopt only what is needed: a team on AWS should not pull Azure code.
- Same operating model on every cloud: same inputs, outputs and tags.
- Ship AWS first without blocking on the others.

## Considered options
1. **One module, `cloud` switch inside.** Pros: single call site. Cons: conditionals everywhere, untestable, couples cloud release cycles.
2. **Per-cloud modules with no shared shape.** Pros: simple. Cons: every consumer relearns each cloud; no portability.
3. **Contract per capability + implementation per cloud (chosen).** Pros: portable interface, independent versions, pull what you need. Cons: contracts must be kept in step across clouds.

## Outcome
Option 3. `contracts/<capability>.md` defines inputs, outputs and tag keys. `modules/<cloud>/<capability>` implements it. Clouds are added in the order AWS, Azure, GCP.

## Consequences
- A contract change is a versioned event that every implementation must follow; contract tests are a target.
- Cloud-specific extras live in clearly named optional inputs, never in the contract core.
- Tag/label keys are identical on every cloud (see the platform FinOps tag contract).
