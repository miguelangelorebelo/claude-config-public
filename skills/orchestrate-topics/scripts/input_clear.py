#!/usr/bin/env python3
"""Check the input line of a Claude Code agent in herdr before you type into it.

usage: input_clear.py <agent>      (a herdr agent name or pane id)
       input_clear.py --selftest

exit 0: the input line is empty, or it shows only a dim suggestion. You can type.
exit 1: the input line holds text that someone typed. Do not type. The text is printed.
exit 2: the agent is blocked at a dialog, or no input box was found. Read the screen.
"""

import json
import re
import subprocess
import sys

RULE = "─" * 20  # Claude Code draws a full-width rule above and below its input box
TOKEN = re.compile(r"(\x1b\[[0-9;?]*[A-Za-z])")


def input_box(screen):
    lines = screen.split("\n")
    rules = [i for i, line in enumerate(lines) if RULE in line]
    for top, bottom in reversed(list(zip(rules, rules[1:]))):
        body = lines[top + 1 : bottom]
        if body and "❯" in body[0]:
            return "\n".join([body[0].split("❯", 1)[1], *body[1:]])
    return None


def dim_after(params, dim):
    codes = [int(code or 0) for code in params.split(";")]
    i = 0
    while i < len(codes):
        if codes[i] in (38, 48, 58):  # a color: skip its arguments (2;r;g;b or 5;n), they are not SGR codes
            i += 5 if codes[i + 1 : i + 2] == [2] else 3
            continue
        if codes[i] in (0, 22):
            dim = False
        elif codes[i] == 2:
            dim = True
        i += 1
    return dim


def typed_text(box):
    dim, text = False, []
    for token in TOKEN.split(box):
        if token.startswith("\x1b["):
            if token.endswith("m"):
                dim = dim_after(token[2:-1], dim)
        elif not dim:
            text.append(token)
    return "".join(text).replace("\xa0", " ").strip()


def herdr(*args):
    run = subprocess.run(["herdr", *args], capture_output=True, text=True)
    if run.returncode:
        print(run.stderr.strip() or run.stdout.strip(), file=sys.stderr)
        sys.exit(2)
    return run.stdout


def main(agent):
    if json.loads(herdr("agent", "get", agent))["result"]["agent"]["agent_status"] == "blocked":
        print("blocked: a dialog is open. Read the screen.")
        return 2
    box = input_box(herdr("agent", "read", agent, "--source", "visible", "--format", "ansi"))
    if box is None:
        print("no input box found. Read the screen.")
        return 2
    text = typed_text(box)
    if text:
        print(f"typed text: {text!r}")
        return 1
    return 0


def selftest():
    rule = "\x1b[38;2;136;136;136m" + "─" * 40 + "\x1b[0m"

    def screen(line):
        return "\n".join(["output", rule, line, rule, "  status line"])

    cases = {
        "\x1b[0m\x1b[38;2;153;153;153m❯\xa0\x1b[0m\r": "",  # empty
        "❯\xa0\x1b[0m\x1b[2mrun the tests\x1b[0m\r": "",  # dim suggestion
        "❯\xa0\x1b[0mfix the build\r": "fix the build",  # typed
        "❯\xa0\x1b[38;2;2;2;2mhello\x1b[0m": "hello",  # typed in a color whose arguments hold a 2
    }
    for line, expected in cases.items():
        assert typed_text(input_box(screen(line))) == expected, line
    assert typed_text(input_box(screen("❯ two\n  lines"))) == "two\n  lines"
    assert input_box("Do you want to proceed?\n❯ 1. Yes") is None
    print("selftest ok")


if __name__ == "__main__":
    if sys.argv[1:] == ["--selftest"]:
        selftest()
    elif len(sys.argv) == 2:
        sys.exit(main(sys.argv[1]))
    else:
        print(__doc__, file=sys.stderr)
        sys.exit(2)
