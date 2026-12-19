#!/usr/bin/env python3
r"""Phase 8 - repeatability: compare several audit runs.

Reads   results/repeatability/run_*/controls.json (and results/after)
Writes  results/repeatability/comparison.txt
Run     .\.venv\Scripts\python.exe tools\compare_runs.py
"""
import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def load(folder):
    data = json.loads((Path(folder) / "controls.json").read_text(encoding="utf-8-sig"))
    sig = {c["id"]: (c["status"], len(c.get("violations") or []),
                     len(c.get("to_justify") or [])) for c in data["controls"]}
    return data["meta"], sig


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--runs", default=str(ROOT / "results" / "repeatability"))
    ap.add_argument("--ref", default=str(ROOT / "results" / "after"))
    a = ap.parse_args()
    runs = sorted(p for p in Path(a.runs).glob("run_*") if (p / "controls.json").exists())
    if len(runs) < 2:
        print("Need at least two run_* folders with controls.json in " + a.runs)
        return 1
    ref_meta, ref_sig = load(a.ref)
    lines = ["Repeatability check of audit/run_audit.py on the hardened database",
             "=" * 66, ""]
    problems = []
    for p in [Path(a.ref)] + runs:
        meta, sig = load(p)
        lines.append("%-12s compliant=%s to_justify=%s non_compliant=%s rate=%s%% started=%s" % (
            p.name, meta.get("compliant"), meta.get("to_justify"),
            meta.get("non_compliant"), meta.get("compliance_rate_percent"),
            meta.get("started_at")))
        if p.name != Path(a.ref).name and sig != ref_sig:
            for cid in sorted(set(sig) | set(ref_sig)):
                if sig.get(cid) != ref_sig.get(cid):
                    problems.append("%s %s: %s instead of %s" % (
                        p.name, cid, sig.get(cid), ref_sig.get(cid)))
    lines.append("")
    lines.append("Compared fields: status, number of violations, number of items to justify")
    if problems:
        lines.append("RESULT: DIFFERENCES FOUND")
        lines += ["  " + x for x in problems]
    else:
        lines.append("RESULT: IDENTICAL - %d runs give the same verdict and the same "
                     "number of findings for all %d controls." % (len(runs), len(ref_sig)))
    text = "\n".join(lines) + "\n"
    (Path(a.runs) / "comparison.txt").write_text(text, encoding="utf-8")
    print(text)
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
