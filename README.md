# ai-integration-readiness-map

Companion architectural readiness matrix for **One Blue AI: Reading the Cards on Enterprise Transformation**.

## Build (A3 PDF)

Requires `python >= 3.10` and `typst` CLI in `PATH`.

```bash
python3 scripts/build_pdf.py


---

### Quick Local Initialization Commands

```bash
mkdir -p ai-integration-readiness-map/{data,templates,scripts,dist}
cd ai-integration-readiness-map
git init
printf "dist/\n__pycache__/\n" > .gitignore
# drop in data/readiness_matrix.json, templates/readiness_map_a3.typ, scripts/build_pdf.py, README.md
chmod +x scripts/build_pdf.py
python3 scripts/build_pdf.py
