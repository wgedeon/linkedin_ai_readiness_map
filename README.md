# AI Readiness & Compliance Map

Companion repository for [*A Card Read on Enterprise Transformation*](https://www.linkedin.com/pulse/card-read-enterprise-transformation-walid-gedeon-zop7e).

Contains a 24-cell evaluation matrix (6 lifecycle phases × 4 truth planes), a `T0–T3` readiness scale, a `T1` Bounded Proposal Gate reference pattern, and a Typst generator for the printable A3 landscape matrix.

## Layout

- `data/readiness_matrix.json` — matrix cells, readiness tiers, and gate rules
- `scripts/build_pdf.py` — compiles the A3 landscape PDF via Typst
- `templates/` — Typst layout sources
- `dist/readiness-compliance-map.pdf` — generated output artifact

## Model Summary

- **Lifecycle phases (`01`–`06`):** Ideation & Impact Analysis, Build & Integration, Controlled Delivery & Experimentation, Telemetry & Outcome Analysis, Operate & Govern, Deprecate & Retire.
- **Truth planes:** Knowledge & Discovery, Proposals & Triage, Assisted Interaction, Deterministic Spine.
- **Readiness tiers:** `T0` Safe (Accelerate), `T1` Bounded (Draft + Gate), `T2` Friction (Strict Containment), `T3` No-Go (Deterministic Only).
- **Proposal Gate (`T1`):** Schema & syntax validation (no silent coercion, no patching unknown keys, no fallbacks), domain invariants & bounds, and blast-radius/approval policy (`ACCEPT` | `QUARANTINE` | `REJECT`).

## Setup

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt
```

## Rebuild PDF

```bash
python3 scripts/build_pdf.py
