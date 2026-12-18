# Pattern: Bounded Proposal Gate (`T1`)

## Intent
Allow probabilistic systems (LLMs, classifiers, extractors) to draft structured changes
without granting them direct write authority over systems of record.

## Non-Goals
- Replacing schema migrations, ACID transactions, or authorization policies.
- Auto-retrying failed proposals with unconstrained temperature/prompt loops.

## Topology
[Context + Read-Only State] -> [Model] -> ProposalEnvelope
  -> (1) Schema & Syntax Gate
  -> (2) Invariant & Policy Gate
  -> (3) Blast-Radius / Approval Gate
  -> [Deterministic Committer] -> State + Audit Log
  (any failure -> Quarantine / Reject / Deterministic Fallback)

## Minimum Contract
- **ProposalEnvelope**: `proposal_id`, `idempotency_key`, `target_ref`, `payload`, `provenance` (`model`, `weights_hash`, `inputs_digest`).
- **Gate Verdict**: `ACCEPT | QUARANTINE | REJECT` + machine-readable `reason_codes[]`.
- **Committer Rule**: Committer accepts *only* signed/verdicted envelopes; idempotent on `idempotency_key`.

## Failure Modes & Controls
- **Schema drift / hallucinated fields**: Hard reject at Gate 1; never `PATCH` unknown keys.
- **Subtle invariant violation** (valid JSON, wrong business rule): Gate 2 blocks; emit diff for human/rules review.
- **Retry storms**: Cap retries (e.g., 1–2 schema-guided repairs); fall back to deterministic template or operator queue.
