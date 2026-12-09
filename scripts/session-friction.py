#!/usr/bin/env python3
"""Segnali di attrito da un transcript di Claude Code (per /retro): modelli ed effort, tool usati,
errori con il comando che li ha causati, dinieghi, blocchi, comandi slash, messaggi dell'utente.
Uso: session-friction.py <sessione.jsonl> [--since AAAA-MM-GG] | --selftest"""
import collections, json, re, sys

SIGNALS = ("Bloccato da pre_tool_guard", "auto mode classifier", "Quality gate fallito", "changed on disk",
           "File has not been read", "String to replace not found", "no matches found", "timed out")


TS = re.compile(r'"timestamp":\s*"(\d{4}-\d\d-\d\d)')


def scan(lines, since=""):
    r = dict(models=collections.Counter(), tools=collections.Counter(), signals=collections.Counter(),
             errors=[], users=[])
    calls = {}
    for line in lines:
        if since:  # filtro per data prima di decodificare: le righe arrivano a MB
            d = TS.search(line)
            if not d or d.group(1) < since:
                continue
        try:
            e = json.loads(line)
        except ValueError:
            continue
        m = e.get("message") or {}
        content = m.get("content")
        if e.get("type") == "assistant":
            r["models"][f'{m.get("model")}/{e.get("effort")}'] += 1
            for x in content or []:
                if isinstance(x, dict) and x.get("type") == "tool_use":
                    r["tools"][x["name"]] += 1
                    inp = x.get("input") or {}
                    arg = inp.get("command") or inp.get("file_path") or inp.get("skill") or inp.get("subagent_type") or ""
                    calls[x["id"]] = (x["name"], arg[:100])
        elif e.get("type") == "user":
            parts = [{"type": "text", "text": content}] if isinstance(content, str) else content or []
            for x in parts:
                if not isinstance(x, dict):
                    continue
                if x.get("type") == "text":
                    t = x["text"]
                    for s in re.findall(r"<command-name>/?([\w:.-]+)</command-name>", t):
                        r["signals"]["/" + s] += 1
                    if not t.startswith("<"):
                        r["users"].append(t[:160].replace("\n", " "))
                elif x.get("type") == "tool_result":
                    body = x.get("content")
                    body = body if isinstance(body, str) else json.dumps(body, ensure_ascii=False)
                    for s in SIGNALS:
                        if s in body:
                            r["signals"][s] += 1
                    if x.get("is_error"):
                        name, arg = calls.get(x.get("tool_use_id"), ("?", ""))
                        r["errors"].append(f"{name}: {arg} => {body[:140]}".replace("\n", " "))
    return r


def report(r):
    print("modelli:", dict(r["models"]))
    print("tool:", dict(r["tools"].most_common(10)))
    print("segnali:", dict(r["signals"]))
    print(f"errori ({len(r['errors'])}):", *("  - " + x for x in r["errors"][:30]), sep="\n")
    print(f"messaggi utente ({len(r['users'])}):", *("  > " + u for u in r["users"][:50]), sep="\n")


def selftest():
    ev = [
        {"type": "assistant", "timestamp": "2026-01-01T00:00", "effort": "high",
         "message": {"model": "m1", "content": [{"type": "tool_use", "id": "a", "name": "Bash", "input": {"command": "ls x*"}}]}},
        {"type": "user", "timestamp": "2026-01-01T00:01",
         "message": {"content": [{"type": "tool_result", "tool_use_id": "a", "is_error": True, "content": "zsh: no matches found: x*"}]}},
        {"type": "user", "timestamp": "2026-02-01T00:00",
         "message": {"content": "<command-name>/retro</command-name>"}},
        {"type": "user", "timestamp": "2026-02-01T00:01", "message": {"content": "applica e committa"}},
    ]
    lines = [json.dumps(x) for x in ev]
    r = scan(lines)
    assert r["models"] == {"m1/high": 1}, r["models"]
    assert r["errors"] == ["Bash: ls x* => zsh: no matches found: x*"], r["errors"]
    assert r["signals"]["no matches found"] == 1 and r["signals"]["/retro"] == 1, r["signals"]
    assert r["users"] == ["applica e committa"], r["users"]
    r = scan(lines, since="2026-02-01")
    assert not r["errors"] and r["users"] == ["applica e committa"], r
    print("selftest ok")


if __name__ == "__main__":
    a = sys.argv[1:]
    if a == ["--selftest"]:
        selftest()
    elif a and a[0] != "--since":
        since = a[a.index("--since") + 1] if "--since" in a else ""
        with open(a[0], errors="ignore") as f:
            report(scan(f, since))
    else:
        sys.exit(__doc__)
