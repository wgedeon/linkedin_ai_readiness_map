#!/usr/bin/env python3
"""Fail-fast A3 Readiness Map PDF builder."""

from __future__ import annotations

import json
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA_FILE = ROOT / "data" / "readiness_matrix.json"
TEMPLATE_FILE = ROOT / "templates" / "readiness_map_a3.typ"
OUTPUT_PDF = ROOT / "dist" / "one-blue-ai-readiness-map-a3.pdf"

HEX_RE = re.compile(r"^#[0-9A-Fa-f]{6}$")


def fail_crying(reason: str) -> None:
    print(f"\n[ABORTING] {reason}", file=sys.stderr)
    sys.exit(1)


def require_file(path: Path, label: str) -> None:
    if not path.is_file():
        fail_crying(f"Missing required {label}: {path}")


def validate_contract(data: dict) -> None:
    # 1. Paper form check (strictly A3 landscape)
    if data.get("paper_format") != "A3":
        fail_crying(f"paper_format must be 'A3', got {data.get('paper_format')!r}")
    if data.get("orientation") != "landscape":
        fail_crying(f"orientation must be 'landscape', got {data.get('orientation')!r}")

    # 2. Required top-level metadata
    for key in ("schema_version", "title", "subtitle", "author", "date"):
        val = data.get(key)
        if not isinstance(val, str) or not val.strip():
            fail_crying(f"Missing or empty metadata field: '{key}'")

    # 3. Tiers check
    tiers = data.get("tiers")
    if not isinstance(tiers, list) or len(tiers) != 4:
        fail_crying("Expected exactly 4 semantic readiness tiers.")

    tier_ids: set[str] = set()
    for t in tiers:
        for req in ("id", "label", "posture", "fill_hex", "border_hex", "text_hex"):
            if not isinstance(t.get(req), str) or not t[req].strip():
                fail_crying(f"Tier missing required field '{req}': {t}")
        for hex_key in ("fill_hex", "border_hex", "text_hex"):
            if not HEX_RE.match(t[hex_key]):
                fail_crying(f"Invalid hex color '{t[hex_key]}' in tier '{t['id']}'")
        if t["id"] in tier_ids:
            fail_crying(f"Duplicate tier id: '{t['id']}'")
        tier_ids.add(t["id"])

    # 4. Axes check
    axes = data.get("axes")
    if not isinstance(axes, dict):
        fail_crying("Missing 'axes' object.")

    phases = axes.get("lifecycle_phases")
    perspectives = axes.get("value_perspectives")
    if not isinstance(phases, list) or len(phases) != 6:
        fail_crying("Expected exactly 6 lifecycle_phases.")
    if not isinstance(perspectives, list) or len(perspectives) != 4:
        fail_crying("Expected exactly 4 value_perspectives.")

    phase_ids = [p.get("id") for p in phases]
    perspective_ids = [p.get("id") for p in perspectives]
    if any(not isinstance(x, str) or not x for x in phase_ids) or len(set(phase_ids)) != 6:
        fail_crying("Invalid or duplicate lifecycle_phases IDs.")
    if any(not isinstance(x, str) or not x for x in perspective_ids) or len(set(perspective_ids)) != 4:
        fail_crying("Invalid or duplicate value_perspectives IDs.")

    # 5. Complete 6x4 Cartesian grid check
    cells = data.get("cells")
    if not isinstance(cells, list) or len(cells) != 24:
        fail_crying(f"Expected 24 cells (6x4), found {len(cells) if isinstance(cells, list) else 'none'}.")

    expected_pairs = {(ph, pr) for ph in phase_ids for pr in perspective_ids}
    seen_pairs: set[tuple[str, str]] = set()

    for cell in cells:
        ph = cell.get("phase_id")
        pr = cell.get("perspective_id")
        tid = cell.get("tier_id")
        if (ph, pr) not in expected_pairs:
            fail_crying(f"Cell references unknown coordinate ({ph!r}, {pr!r}).")
        if (ph, pr) in seen_pairs:
            fail_crying(f"Duplicate cell at coordinate ({ph!r}, {pr!r}).")
        if tid not in tier_ids:
            fail_crying(f"Cell ({ph}, {pr}) references unknown tier_id {tid!r}.")
        for text_key in ("summary", "contract"):
            if not isinstance(cell.get(text_key), str) or not cell[text_key].strip():
                fail_crying(f"Cell ({ph}, {pr}) has empty '{text_key}'.")
        seen_pairs.add((ph, pr))

    if seen_pairs != expected_pairs:
        missing = sorted(expected_pairs - seen_pairs)
        fail_crying(f"Missing matrix coordinates: {missing}")


def compile_typst(root: Path, template: Path, output_pdf: Path, rel_data: str) -> None:
    output_pdf.parent.mkdir(parents=True, exist_ok=True)

    if shutil.which("typst") is not None:
        cmd = [
            "typst",
            "compile",
            "--root",
            str(root),
            "--input",
            f"data_path={rel_data}",
            str(template),
            str(output_pdf),
        ]
        result = subprocess.run(cmd, capture_output=True, text=True)
        if result.returncode != 0:
            fail_crying(f"Typst CLI failed:\n{result.stderr.strip()}")
        return

    try:
        import typst  # type: ignore[import-not-found]
    except ImportError:
        fail_crying("Neither 'typst' CLI in PATH nor Python 'typst' package is installed.")

    try:
        typst.compile(
            str(template),
            output=str(output_pdf),
            root=str(root),
            sys_inputs={"data_path": rel_data},
        )
    except Exception as exc:
        fail_crying(f"Python typst compile failed: {exc}")


def main() -> None:
    require_file(DATA_FILE, "JSON matrix data")
    require_file(TEMPLATE_FILE, "Typst template")

    try:
        raw = DATA_FILE.read_text(encoding="utf-8")
        data = json.loads(raw)
    except Exception as exc:
        fail_crying(f"Failed to parse JSON data: {exc}")

    if not isinstance(data, dict):
        fail_crying("Top-level JSON value must be an object.")

    validate_contract(data)

    # rel_data = DATA_FILE.relative_to(ROOT).as_posix()
    rel_data = "/" + DATA_FILE.relative_to(ROOT).as_posix()
    compile_typst(ROOT, TEMPLATE_FILE, OUTPUT_PDF, rel_data)

    if not OUTPUT_PDF.is_file() or OUTPUT_PDF.stat().st_size == 0:
        fail_crying("Typst succeeded but output PDF is missing or empty.")

    print(f"[DONE] Built A3 PDF -> {OUTPUT_PDF}")

if __name__ == "__main__":
    main()
