# ai-integration-readiness-map

Companion architectural readiness matrix for **One Blue AI: Reading the Cards on Enterprise Transformation**.

## Build (A3 PDF)

Requires `python >= 3.10` and `typst` CLI in `PATH`.

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt
python3 scripts/build_pdf.py
```
