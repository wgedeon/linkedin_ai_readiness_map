# One Blue AI — Readiness Matrix & Bounded Proposal Gate

Probabilistic systems can draft; deterministic seams decide what commits.
This repo pairs a **24-cell Concept-to-Retire readiness matrix** (`T0`–`T3`) with the **Proposal Gate** pattern used to keep `T1` (`Bounded`) workloads out of systems of record.

## The Pattern: Bounded Proposal Gate (`T1`)
- **No direct writes:** Models emit a typed `ProposalEnvelope` (`proposal_id`, `idempotency_key`, `target_ref`, `payload`, `provenance`).
- **Three deterministic gates:**
  1. Schema & syntax validation
  2. Domain invariants, bounds & referential integrity
  3. Blast-radius / approval policy (`ACCEPT | QUARANTINE | REJECT`)
- **Idempotent committer:** Only verdicted envelopes hit state; retries are capped; audit logs retain inputs, model/prompt version, verdict, and tx ID.

## Readiness Tiers (Quick Reference)
- `T0` Safe (Accelerate) — low blast radius, human review intact
- `T1` Bounded (Draft + Gate) — proposal engine behind deterministic checks
- `T2` Friction (Strict Containment) — fix schemas/contracts before adding autonomy
- `T3` No-Go (Deterministic Only) — zero probabilistic authority over state

## Setup

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt
```

## Update & Rebuild
1. Edit `data/readiness_matrix.json` (keep `tiers[].id` stable; tune `fill_hex`, `border_hex`, `text_hex`, cells, and `Gate:` contracts).
2. Compile the A3 landscape sheet:
    ```bash
    python3 scripts/build_pdf.py
    ```
