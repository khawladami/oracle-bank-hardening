#!/usr/bin/env python3
r"""Phase 8 - before / after comparison of two audit result folders.

Reads   results/before/controls.json and results/after/controls.json
Writes  results/comparison/before_after.csv, summary.json, summary.txt,
        chart_status.png, chart_categories.png
Run     .\.venv\Scripts\python.exe tools\compare_before_after.py
"""
import argparse
import csv
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RANK = {"NON_CONFORME": 0, "A_JUSTIFIER": 1, "CONFORME": 2}
DELIM = ","  # change to ";" if Excel (French settings) shows one column


def load(folder):
    path = Path(folder) / "controls.json"
    data = json.loads(path.read_text(encoding="utf-8-sig"))
    return data, {c["id"]: c for c in data["controls"]}


def n(items):
    return len(items or [])


def totals(ctls):
    s = {"controls_evaluated": len(ctls), "compliant": 0, "to_justify": 0,
         "non_compliant": 0, "violations": 0, "items_to_justify": 0}
    for c in ctls.values():
        key = {"CONFORME": "compliant", "A_JUSTIFIER": "to_justify",
               "NON_CONFORME": "non_compliant"}[c["status"]]
        s[key] += 1
        s["violations"] += n(c.get("violations"))
        s["items_to_justify"] += n(c.get("to_justify"))
    s["compliance_rate_percent"] = round(100.0 * s["compliant"] / len(ctls), 1)
    return s


def by_category(ctls):
    cats = {}
    for c in ctls.values():
        d = cats.setdefault(c.get("category", "?"), [0, 0])
        d[1] += 1
        if c["status"] == "CONFORME":
            d[0] += 1
    return cats


def charts(out, tb, ta, cb, ca):
    try:
        import matplotlib
        matplotlib.use("Agg")
        import matplotlib.pyplot as plt
        import matplotlib.ticker
    except ImportError:
        print("matplotlib missing: charts skipped. Install it with:")
        print(r"  .\.venv\Scripts\python.exe -m pip install matplotlib")
        return False
    colors = {"Compliant": "#2e7d32", "To justify": "#f9a825",
              "Non-compliant": "#c62828"}
    fig, ax = plt.subplots(figsize=(6.4, 4.2))
    for i, t in enumerate((tb, ta)):
        bottom = 0
        for label, key in (("Compliant", "compliant"),
                           ("To justify", "to_justify"),
                           ("Non-compliant", "non_compliant")):
            v = t[key]
            ax.bar(i, v, 0.55, bottom=bottom, color=colors[label],
                   label=label if i == 0 else None)
            if v:
                ax.text(i, bottom + v / 2, str(v), ha="center", va="center",
                        color="white", fontweight="bold")
            bottom += v
    ax.set_xticks([0, 1])
    ax.set_xticklabels(["Before hardening\n(%.1f %%)" % tb["compliance_rate_percent"],
                        "After hardening\n(%.1f %%)" % ta["compliance_rate_percent"]])
    ax.set_ylabel("Number of controls")
    ax.yaxis.set_major_locator(matplotlib.ticker.MaxNLocator(integer=True))
    ax.set_title("Control status before and after hardening")
    ax.legend(frameon=False, loc="upper center", ncol=3,
              bbox_to_anchor=(0.5, -0.14))
    for s in ("top", "right"):
        ax.spines[s].set_visible(False)
    fig.tight_layout()
    fig.savefig(out / "chart_status.png", dpi=200)
    plt.close(fig)

    cats = sorted(set(cb) | set(ca))
    rate = lambda d, k: 100.0 * d[k][0] / d[k][1] if k in d and d[k][1] else 0
    fig, ax = plt.subplots(figsize=(6.8, 4.2))
    w = 0.38
    for j, (d, label, col) in enumerate(((cb, "Before", "#9e9e9e"),
                                          (ca, "After", "#1565c0"))):
        xs = [i + (j - 0.5) * w for i in range(len(cats))]
        vals = [rate(d, k) for k in cats]
        ax.bar(xs, vals, w, color=col, label=label)
        for x, v in zip(xs, vals):
            ax.text(x, v + 1.5, "%d" % round(v), ha="center", fontsize=8)
    ax.set_xticks(range(len(cats)))
    ax.set_xticklabels(cats, rotation=20, ha="right")
    ax.set_ylim(0, 125)
    ax.set_yticks([0, 20, 40, 60, 80, 100])
    ax.set_ylabel("Compliant controls (%)")
    ax.set_title("Compliance rate by category")
    ax.legend(frameon=False, ncol=2, loc="upper center")
    for s in ("top", "right"):
        ax.spines[s].set_visible(False)
    fig.tight_layout()
    fig.savefig(out / "chart_categories.png", dpi=200)
    plt.close(fig)
    return True


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--before", default=str(ROOT / "results" / "before"))
    ap.add_argument("--after", default=str(ROOT / "results" / "after"))
    ap.add_argument("--out", default=str(ROOT / "results" / "comparison"))
    a = ap.parse_args()
    out = Path(a.out)
    out.mkdir(parents=True, exist_ok=True)
    mb, cb = load(a.before)
    ma, ca = load(a.after)
    if set(cb) != set(ca):
        print("The two folders do not contain the same controls.")
        return 1

    rows, improved, regressed, same = [], [], [], []
    for cid in sorted(cb):
        b, af = cb[cid], ca[cid]
        if RANK[af["status"]] > RANK[b["status"]]:
            change = "IMPROVED"
            improved.append(cid)
        elif RANK[af["status"]] < RANK[b["status"]]:
            change = "REGRESSED"
            regressed.append(cid)
        else:
            change = "UNCHANGED"
            same.append(cid)
        rows.append({
            "control_id": cid, "category": b.get("category", ""),
            "title": b.get("title", ""),
            "status_before": b["status"], "status_after": af["status"],
            "findings_before": n(b.get("violations")) + n(b.get("to_justify")),
            "findings_after": n(af.get("violations")) + n(af.get("to_justify")),
            "change": change})
    fields = list(rows[0])
    with open(out / "before_after.csv", "w", newline="",
              encoding="utf-8-sig") as fh:
        w = csv.DictWriter(fh, fieldnames=fields, delimiter=DELIM)
        w.writeheader()
        w.writerows(rows)

    tb, ta = totals(cb), totals(ca)
    catb, cata = by_category(cb), by_category(ca)
    still = [r for r in rows if r["status_after"] != "CONFORME"]
    summary = {
        "before": tb, "after": ta,
        "improved_controls": improved, "regressed_controls": regressed,
        "unchanged_controls": same,
        "still_not_compliant": [
            {"control_id": r["control_id"], "title": r["title"],
             "findings_before": r["findings_before"],
             "findings_after": r["findings_after"]} for r in still],
        "findings_reduction_percent": round(
            100.0 * (1 - ta["violations"] / tb["violations"]), 1)
            if tb["violations"] else None,
        "by_category": {k: {"before": catb.get(k, [0, 0]), "after": cata.get(k, [0, 0])}
                        for k in sorted(set(catb) | set(cata))},
        "source": {"before_started": mb["meta"].get("started_at"),
                   "after_started": ma["meta"].get("started_at")},
    }
    (out / "summary.json").write_text(
        json.dumps(summary, indent=2, ensure_ascii=True), encoding="utf-8")

    t = ["Before / after hardening - summary", "=" * 36, "",
         "                     before    after",
         "Controls evaluated   %6d   %6d" % (tb["controls_evaluated"], ta["controls_evaluated"]),
         "Compliant            %6d   %6d" % (tb["compliant"], ta["compliant"]),
         "To justify           %6d   %6d" % (tb["to_justify"], ta["to_justify"]),
         "Non-compliant        %6d   %6d" % (tb["non_compliant"], ta["non_compliant"]),
         "Compliance rate (%%)  %6.1f   %6.1f" % (tb["compliance_rate_percent"], ta["compliance_rate_percent"]),
         "Findings (violations)%6d   %6d" % (tb["violations"], ta["violations"]),
         "",
         "Improved controls (%d): %s" % (len(improved), ", ".join(improved) or "-"),
         "Regressed controls (%d): %s" % (len(regressed), ", ".join(regressed) or "-"),
         "Unchanged status (%d): %s" % (len(same), ", ".join(same) or "-"),
         "", "Still not compliant after hardening:"]
    for r in still:
        t.append("  %s %s: findings %d -> %d" % (
            r["control_id"], r["title"], r["findings_before"], r["findings_after"]))
    if not still:
        t.append("  none")
    (out / "summary.txt").write_text("\n".join(t) + "\n", encoding="utf-8")
    print("\n".join(t))
    ok = charts(out, tb, ta, catb, cata)
    print("\nFiles written in %s%s" % (out, "" if ok else " (without charts)"))
    return 1 if regressed else 0


if __name__ == "__main__":
    sys.exit(main())
