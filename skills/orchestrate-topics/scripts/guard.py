#!/usr/bin/env python3
"""Write guard: lift and restore deny rules in a Claude Code settings file.

The user runs it with a ! line in the orchestrator's session. The orchestrator does not edit settings.
It changes only permissions.deny, and it prints the deny count before and after each change.

usage: guard.py SETTINGS status
       guard.py SETTINGS init RULES_FILE   add the rules of RULES_FILE (one per line, # starts a comment)
       guard.py SETTINGS lift RULE...      remove these exact deny rules
       guard.py SETTINGS restore           put back the full deny list that the first lift saved
       guard.py --selftest

The first lift saves the full deny list in SETTINGS.guard-backup. A second lift keeps that backup.
Restore writes the list back, checks it, and removes the backup.
"""

import json
import sys
import tempfile
from pathlib import Path


def deny_of(settings):
    return settings.setdefault("permissions", {}).setdefault("deny", [])


def main(path, command, *args):
    path = Path(path)
    backup = path.with_name(path.name + ".guard-backup")
    settings = json.loads(path.read_text()) if path.exists() else {}
    deny = deny_of(settings)
    before = len(deny)
    if command == "status":
        if not path.exists():
            sys.exit(f"no settings file: {path}")
        lifted = [r for r in json.loads(backup.read_text()) if r not in deny] if backup.exists() else None
        print(f"{before} deny rules. Lift active: {f'yes, lifted {lifted}' if backup.exists() else 'no'}")
        return
    if command == "init" and len(args) == 1:
        if backup.exists():
            sys.exit("a lift is active: restore first")
        lines = [line.strip() for line in Path(args[0]).read_text().splitlines()]
        deny += [r for r in dict.fromkeys(lines) if r and not r.startswith("#") and r not in deny]
    elif command == "lift" and args:
        missing = [r for r in args if r not in deny]
        if missing:
            sys.exit(f"not in the deny list, nothing changed: {missing}")
        if not backup.exists():
            backup.write_text(json.dumps(deny, indent=2) + "\n")
        settings["permissions"]["deny"] = [r for r in deny if r not in args]
    elif command == "restore" and not args:
        if not backup.exists():
            sys.exit("no lift is active")
        settings["permissions"]["deny"] = json.loads(backup.read_text())
    else:
        sys.exit(__doc__)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(settings, indent=2) + "\n")
    after = deny_of(json.loads(path.read_text()))
    if command == "restore":
        if after != json.loads(backup.read_text()):
            sys.exit("restore check failed: the deny list differs from the backup, which stays")
        backup.unlink()
    print(f"deny rules: {before} -> {len(after)}")


def selftest():
    with tempfile.TemporaryDirectory() as tmp:
        settings, rules = Path(tmp, "settings.json"), Path(tmp, "deny.txt")
        other = {"allow": ["Bash(ls:*)"]}
        settings.write_text(json.dumps({"permissions": {**other, "deny": ["A"]}, "env": {"X": "1"}}))
        rules.write_text("# guard\nA\nB\nC\n")
        main(settings, "init", rules)
        main(settings, "lift", "B")
        main(settings, "lift", "C")  # a second lift keeps the full backup
        assert json.loads(settings.read_text())["permissions"]["deny"] == ["A"]
        main(settings, "restore")
        assert json.loads(settings.read_text()) == {"permissions": {**other, "deny": ["A", "B", "C"]}, "env": {"X": "1"}}
        assert not Path(tmp, "settings.json.guard-backup").exists()
        try:
            main(settings, "lift", "B*")
            raise AssertionError("lift must take exact rule names")
        except SystemExit:
            pass
    print("selftest ok")


if __name__ == "__main__":
    if sys.argv[1:] == ["--selftest"]:
        selftest()
    elif len(sys.argv) >= 3:
        main(*sys.argv[1:])
    else:
        sys.exit(__doc__)
