"""Compare two Midnight Food Court UI audit runs (desktop vs phone).

Usage:
    python tools/ui_audit/compare_ui_audit.py DESKTOP.json PHONE.json [--strict]

Each file is the string returned by tools/ui_audit/ui_audit.luau (full JSON or the
"compact" form), captured on the same screen/state (for example: fresh profile, tutorial step 1, Kitchen menu open).

Report sections:
  1. Rule issues found on each platform (offscreen, text-clipped, text-small,
     touch-target, font, button-role, overlap).
  2. Cross-platform consistency for elements present on both screens:
     - same element, different button role / font  -> inconsistent look
     - same element, different wording              -> listed; input hints such as
       "PRESS F" vs "TAP" are expected and marked as input-specific
  3. Elements visible on only one platform (expected for some touch-only controls,
     listed so a missing card is noticed).

Exit code is 1 with --strict when any rule issue or role/font mismatch exists.
"""
import json
import re
import sys

INPUT_HINT = re.compile(r"\[F\]|\[M\]|\bPRESS\b|\bTAP\b|\bHOLD\b|\bCLICK\b|Hold E|Tap|\bF\b", re.I)


def load(path):
    """Read a full JSON run or the compact form (JSON header line + TSV element rows)."""
    with open(path, encoding="utf-8") as handle:
        raw = handle.read().strip()
    try:
        return json.loads(raw)
    except json.JSONDecodeError:
        pass
    lines = raw.splitlines()
    data = json.loads(lines[0])
    elements = []
    for line in lines[1:]:
        cols = line.split("\t")
        cols += [""] * (6 - len(cols))
        elements.append({"path": cols[0], "text": cols[1].replace("\\n", "\n"), "font": cols[2],
                         "role": cols[3], "w": cols[4], "h": cols[5]})
    data["elements"] = elements
    return data


def index(run):
    out = {}
    for element in run.get("elements", []):
        out.setdefault(element["path"], element)
    return out


def describe(run):
    p = run.get("platform", {})
    kind = "touch" if p.get("touch") else "desktop"
    vw, vh = p.get("viewport", [0, 0])
    return f"{kind} {vw}x{vh} (phase {p.get('phase') or '-'}, step {p.get('step')})"


def main(argv):
    # Windows consoles default to a legacy code page; UI text contains emoji and ♥.
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    args =[a for a in argv if not a.startswith("--")]
    strict = "--strict" in argv
    if len(args) != 2:
        print(__doc__)
        return 2
    a, b = load(args[0]), load(args[1])
    problems = 0
    for name, run in (("A", a), ("B", b)):
        issues = run.get("issues", [])
        print(f"== {name}: {describe(run)} : {len(issues)} rule issue(s)")
        by_rule = {}
        for issue in issues:
            by_rule.setdefault(issue["rule"], []).append(issue)
        for rule in sorted(by_rule):
            print(f"  [{rule}] x{len(by_rule[rule])}")
            for issue in by_rule[rule][:12]:
                print(f"    - {issue['path']}: {issue['detail']}")
            if len(by_rule[rule]) > 12:
                print(f"    ... {len(by_rule[rule]) - 12} more")
        problems += len(issues)

    ia, ib = index(a), index(b)
    shared = sorted(set(ia) & set(ib))
    role_diff, font_diff, text_diff = [], [], []
    for path in shared:
        x, y = ia[path], ib[path]
        if x.get("role") and y.get("role") and x["role"] != y["role"]:
            role_diff.append((path, x["role"], y["role"], x.get("text", "")))
        if x.get("font") and y.get("font") and x["font"] != y["font"]:
            font_diff.append((path, x["font"], y["font"]))
        if x.get("text", "") != y.get("text", ""):
            hint = bool(INPUT_HINT.search(x.get("text", "")) or INPUT_HINT.search(y.get("text", "")))
            text_diff.append((path, x.get("text", ""), y.get("text", ""), hint))

    print(f"\n== Shared elements: {len(shared)}")
    print(f"  button role mismatches: {len(role_diff)}")
    for path, ra, rb, text in role_diff:
        print(f"    - {path} '{text[:30]}': A={ra} B={rb}")
    print(f"  font mismatches: {len(font_diff)}")
    for path, fa, fb in font_diff:
        print(f"    - {path}: A={fa} B={fb}")
    unexpected = [d for d in text_diff if not d[3]]
    print(f"  wording differences: {len(text_diff)} ({len(text_diff) - len(unexpected)} input-specific)")
    for path, ta, tb, hint in text_diff:
        tag = "input" if hint else "CHECK"
        print(f"    - [{tag}] {path}: A='{ta[:40]}' B='{tb[:40]}'")
    problems += len(role_diff) + len(font_diff)

    only_a = sorted(set(ia) - set(ib))
    only_b = sorted(set(ib) - set(ia))
    print(f"\n== Only on A: {len(only_a)}")
    for path in only_a[:25]:
        print(f"    - {path} '{ia[path].get('text', '')[:30]}'")
    print(f"== Only on B: {len(only_b)}")
    for path in only_b[:25]:
        print(f"    - {path} '{ib[path].get('text', '')[:30]}'")

    print(f"\nTOTAL rule issues + role/font mismatches: {problems}")
    return 1 if strict and problems else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
