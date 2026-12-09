#!/usr/bin/env python3
"""Invocazioni reali di ogni skill del repo su tutti i transcript di ~/.claude/projects: tool Skill,
comandi slash e letture di ~/.claude/skills/<nome>/SKILL.md (le skill dormienti si leggono come file). Elenca le skill mai usate.
Uso: skill-usage.py [--since AAAA-MM-GG] | --selftest"""
import collections, json, pathlib, re, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
TS = re.compile(r'"timestamp":\s*"(\d{4}-\d\d-\d\d)')
SLASH = re.compile(r"<command-name>/?([\w:.-]+)</command-name>")
READ = re.compile(r"\.claude/skills/([\w.-]+)/SKILL\.md$")  # percorso del routing; le letture in skills/ del repo sono manutenzione


def repo_skills():
    s = ROOT / "skills"
    return sorted({p.stem for p in s.glob("*.md") if p.stem != "CATALOG"} | {p.parent.name for p in s.glob("*/SKILL.md")})


def count(lines, since=""):
    c = collections.Counter()
    for line in lines:
        if not ('"Skill"' in line or "<command-name>" in line or "SKILL.md" in line or "skills/" in line):
            continue  # scarta senza decodificare: i transcript arrivano a 70 MB
        if since:
            d = TS.search(line)
            if not d or d.group(1) < since:
                continue
        try:
            e = json.loads(line)
        except ValueError:
            continue
        content = (e.get("message") or {}).get("content")
        if e.get("type") == "user":
            text = content if isinstance(content, str) else " ".join(
                x.get("text", "") for x in content or [] if isinstance(x, dict) and x.get("type") == "text")
            for s in SLASH.findall(text):
                c[s.split(":")[-1]] += 1
        elif e.get("type") == "assistant":
            for x in content or []:
                if not (isinstance(x, dict) and x.get("type") == "tool_use"):
                    continue
                inp = x.get("input") or {}
                if x["name"] == "Skill":
                    c[str(inp.get("skill", "")).split(":")[-1]] += 1
                elif x["name"] == "Read" and (m := READ.search(inp.get("file_path", ""))):
                    c[m.group(1)] += 1
    return c


def selftest():
    ev = [
        {"type": "user", "timestamp": "2026-01-01", "message": {"content": "<command-name>/retro</command-name>"}},
        {"type": "assistant", "timestamp": "2026-01-02", "message": {"content": [
            {"type": "tool_use", "name": "Skill", "input": {"skill": "anthropic-skills:docx"}},
            {"type": "tool_use", "name": "Read", "input": {"file_path": "/h/.claude/skills/grilling/SKILL.md"}},
            {"type": "tool_use", "name": "Read", "input": {"file_path": "/r/skills/tdd/SKILL.md"}},
            {"type": "tool_use", "name": "Read", "input": {"file_path": "/r/skills/curate-setup.md"}}]}},
        {"type": "user", "timestamp": "2026-03-01", "message": {"content": "<command-name>/grill-me</command-name>"}},
    ]
    lines = [json.dumps(x) for x in ev]
    c = count(lines)
    assert c == {"retro": 1, "docx": 1, "grilling": 1, "grill-me": 1}, c  # tdd e curate-setup: letture del repo
    assert count(lines, since="2026-02-01") == {"grill-me": 1}
    assert "retro" in repo_skills() and "CATALOG" not in repo_skills()
    print("selftest ok")


if __name__ == "__main__":
    a = sys.argv[1:]
    if a == ["--selftest"]:
        selftest(); sys.exit()
    since = a[a.index("--since") + 1] if "--since" in a else ""
    total = collections.Counter()
    for f in (pathlib.Path.home() / ".claude/projects").glob("**/*.jsonl"):
        with f.open(errors="ignore") as fh:
            total += count(fh, since)
    skills = repo_skills()
    used = sorted(((total[s], s) for s in skills if total[s]), reverse=True)
    print(f"skill del repo: {len(skills)}, usate: {len(used)}" + (f" (dal {since})" if since else ""))
    print(*(f"  {n:4} {s}" for n, s in used), sep="\n")
    print("mai usate:", ", ".join(s for s in skills if not total[s]) or "nessuna")
