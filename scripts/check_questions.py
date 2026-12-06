#!/usr/bin/env python3
"""Run the mechanical quiz checks on lesson files. Read-only.

Usage:
    python3 scripts/check_questions.py Content/lessons/I-II.1.json [more files...]

Exits 1 if any problem was found, 0 otherwise.
"""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from quiz_rules import check_quiz  # noqa: E402

OUT_DIR = Path(__file__).resolve().parent / "out"


def load_passages():
    passages = {}
    for path in sorted(OUT_DIR.glob("*.json")):
        parsed = json.loads(path.read_text(encoding="utf-8"))
        for passage in parsed["passages"]:
            passages[passage["id"]] = passage
    return passages


def main(argv):
    if not argv:
        print(__doc__, file=sys.stderr)
        return 2
    passages = load_passages()
    found = False
    for name in argv:
        lesson = json.loads(Path(name).read_text(encoding="utf-8"))
        for article in lesson["articles"]:
            questions = article["questions"]
            problems = check_quiz(questions, passages)
            if problems:
                found = True
                print(f"{article['id']}: {len(questions)} questions, {len(problems)} problem(s)")
                for problem in problems:
                    print(f"    - {problem}")
            else:
                print(f"{article['id']}: {len(questions)} questions, OK")
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
