#!/usr/bin/env python3
"""Parse one question of the Summa from a raw Project Gutenberg text file.

The raw file is never edited. This script reads it, splits one question into
articles and passages, checks its own counts, and writes JSON.

Usage:
    python3 scripts/parse_summa.py scripts/raw/pg17897.txt \
        --part I-II --question 1 --out scripts/out/I-II.1.json
"""
import argparse
import hashlib
import json
import re
import sys
from pathlib import Path

SEPARATOR = re.compile(r"^_{10,}$")
ARTICLE_HEAD = re.compile(
    r"^(?P<ordinal>[A-Z]+) ARTICLE \[(?P<part>[IV-]+), Q\. (?P<q>\d+), Art\. (?P<a>\d+)\]$"
)
ORDINALS = {
    word: number for number, word in enumerate(
        ["FIRST", "SECOND", "THIRD", "FOURTH", "FIFTH", "SIXTH", "SEVENTH", "EIGHTH",
         "NINTH", "TENTH", "ELEVENTH", "TWELFTH", "THIRTEENTH", "FOURTEENTH",
         "FIFTEENTH", "SIXTEENTH"],
        start=1,
    )
}
COUNT_LINE = re.compile(r"^\(In (?P<word>[A-Za-z-]+) Articles?\)$")
INQUIRY = re.compile(r"^\((\d+)\) ")

NUMBER_WORDS = {
    "One": 1, "Two": 2, "Three": 3, "Four": 4, "Five": 5, "Six": 6,
    "Seven": 7, "Eight": 8, "Nine": 9, "Ten": 10, "Eleven": 11,
    "Twelve": 12, "Thirteen": 13, "Fourteen": 14, "Fifteen": 15,
    "Sixteen": 16,
}

# (pattern, kind). The label is stripped from the stored text.
LABELS = [
    (re.compile(r"^(?:Objection|Obj\.) (\d+): "), "objection"),
    (re.compile(r"^Reply Obj\. (\d+): "), "reply"),
    (re.compile(r"^_On the contrary,_ "), "onTheContrary"),
    (re.compile(r"^_I answer that,_ "), "answer"),
]

SMALL_WORDS = {"a", "an", "and", "for", "in", "of", "the", "to"}

CORRECTIONS = Path(__file__).resolve().parent / "corrections.json"
CORRECTION_KEYS = ("passage", "old", "new", "reason")


def apply_corrections(passages, corrections, errors):
    """Apply corrections whose passage is in `passages`. Return those applied.

    Each `old` must occur exactly once across the passage's paragraphs.
    Corrections for passages not in `passages` are ignored here.
    """
    by_id = {p["id"]: p for p in passages}
    applied = []
    for correction in corrections:
        passage_id = correction.get("passage")
        if passage_id not in by_id:
            continue
        missing = [k for k in CORRECTION_KEYS if not correction.get(k)]
        if missing:
            errors.append(f"{passage_id}: correction is missing or has empty {missing}")
            continue
        paragraphs = by_id[passage_id]["paragraphs"]
        old = correction["old"]
        count = sum(paragraph.count(old) for paragraph in paragraphs)
        if count != 1:
            errors.append(
                f"{passage_id}: correction text found {count} times, expected exactly 1"
            )
            continue
        for index, paragraph in enumerate(paragraphs):
            if old in paragraph:
                paragraphs[index] = paragraph.replace(old, correction["new"])
                break
        applied.append(correction)
    return applied


def split_blocks(text):
    """Split the file into blocks of lines at the long underscore rules."""
    blocks = [[]]
    for line in text.split("\n"):
        if SEPARATOR.match(line):
            blocks.append([])
        else:
            blocks[-1].append(line)
    return blocks


def to_paragraphs(lines):
    """Group lines into paragraphs at blank lines and unwrap each one."""
    paragraphs = []
    current = []
    for line in lines:
        stripped = line.strip()
        starts_passage = any(pattern.match(stripped) for pattern, _ in LABELS)
        if current and (not stripped or starts_passage):
            paragraphs.append(" ".join(current))
            current = []
        if stripped:
            current.append(stripped)
    if current:
        paragraphs.append(" ".join(current))
    return paragraphs


def title_case(raw):
    words = raw.lower().split()
    out = []
    for index, word in enumerate(words):
        if index > 0 and word in SMALL_WORDS:
            out.append(word)
        else:
            out.append(word[:1].upper() + word[1:])
    return " ".join(out)


def first_nonblank(lines):
    for line in lines:
        if line.strip():
            return line.strip()
    return ""


def parse_question_header(lines, errors):
    """Return (title, declared article count, number of inquiry points)."""
    count_index = None
    for index, line in enumerate(lines):
        if COUNT_LINE.match(line.strip()):
            count_index = index
            break
    if count_index is None:
        errors.append("question header: no '(In N Articles)' line found")
        return "", 0, 0
    word = COUNT_LINE.match(lines[count_index].strip()).group("word")
    declared = NUMBER_WORDS.get(word, 0)
    if declared == 0:
        errors.append(f"question header: unknown number word '{word}'")
    title_lines = []
    index = count_index - 1
    while index >= 0 and lines[index].strip():
        title_lines.insert(0, lines[index].strip())
        index -= 1
    title = title_case(" ".join(title_lines))
    inquiry_points = sum(1 for p in to_paragraphs(lines) if INQUIRY.match(p))
    return title, declared, inquiry_points


def parse_article(lines, article_id, errors):
    """Return (title, passages) for one article block."""
    paragraphs = to_paragraphs(lines)
    if len(paragraphs) < 3:
        errors.append(f"{article_id}: too few paragraphs")
        return "", []
    title = paragraphs[1]
    passages = []
    current = None
    for paragraph in paragraphs[2:]:
        # The Gutenberg volunteer restored a few missing passages in square
        # brackets, e.g. "[Reply Obj. 1: ...]". Treat those as the passage.
        if paragraph.startswith("[") and paragraph.endswith("]") and any(
            pattern.match(paragraph[1:]) for pattern, _ in LABELS
        ):
            paragraph = paragraph[1:-1]
        matched = False
        for pattern, kind in LABELS:
            match = pattern.match(paragraph)
            if not match:
                continue
            number = int(match.group(1)) if pattern.groups else None
            if kind == "objection":
                suffix = f"obj{number}"
            elif kind == "reply":
                suffix = f"reply{number}"
            elif kind == "onTheContrary":
                suffix = "contra"
            else:
                suffix = "answer"
            current = {
                "id": f"{article_id}.{suffix}",
                "articleID": article_id,
                "kind": kind,
                "number": number,
                "order": len(passages) + 1,
                "paragraphs": [paragraph[match.end():]],
            }
            passages.append(current)
            matched = True
            break
        if matched:
            continue
        if current is None:
            errors.append(f"{article_id}: text before the first labelled passage")
            continue
        current["paragraphs"].append(paragraph)
    return title, passages


def check_article(article_id, passages, errors, notes):
    ids = [p["id"] for p in passages]
    for passage_id in sorted(set(ids)):
        if ids.count(passage_id) > 1:
            errors.append(f"{passage_id}: appears more than once")
    kinds = [p["kind"] for p in passages]
    if kinds.count("answer") != 1:
        errors.append(f"{article_id}: expected 1 answer, found {kinds.count('answer')}")
    if kinds.count("onTheContrary") != 1:
        errors.append(
            f"{article_id}: expected 1 'on the contrary', found {kinds.count('onTheContrary')}"
        )
    objections = [p["number"] for p in passages if p["kind"] == "objection"]
    replies = [p["number"] for p in passages if p["kind"] == "reply"]
    if objections != list(range(1, len(objections) + 1)):
        errors.append(f"{article_id}: objections are not numbered 1..n: {objections}")
    if replies != sorted(set(replies)) or not set(replies) <= set(objections):
        errors.append(
            f"{article_id}: replies {replies} do not match objections {objections}"
        )
    elif replies != objections:
        missing = [n for n in objections if n not in replies]
        notes.append(f"{article_id}: no separate reply to objection(s) {missing}")
    expected = (
        ["objection"] * len(objections)
        + ["onTheContrary", "answer"]
        + ["reply"] * len(replies)
    )
    if kinds != expected and kinds.count("answer") == 1 and kinds.count("onTheContrary") == 1:
        errors.append(f"{article_id}: passages are out of the usual order: {kinds}")


def word_count(passages):
    return sum(len(p.split()) for passage in passages for p in passage["paragraphs"])


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("raw", type=Path)
    parser.add_argument("--part", required=True)
    parser.add_argument("--question", required=True, type=int)
    parser.add_argument("--out", required=True, type=Path)
    parser.add_argument("--corrections", type=Path, default=CORRECTIONS)
    args = parser.parse_args()

    raw_bytes = args.raw.read_bytes()
    text = raw_bytes.decode("utf-8").replace("\r\n", "\n")
    blocks = split_blocks(text)

    question_id = f"{args.part}.{args.question}"
    errors = []
    notes = []
    article_blocks = []
    header_block = None
    for index, block in enumerate(blocks):
        match = ARTICLE_HEAD.match(first_nonblank(block))
        if not match:
            continue
        if match.group("part") != args.part or int(match.group("q")) != args.question:
            continue
        if not article_blocks:
            header_block = blocks[index - 1]
        number = int(match.group("a"))
        ordinal = ORDINALS.get(match.group("ordinal"))
        if ordinal is not None and ordinal != number:
            # The raw file has a few wrong numbers in headings. The word is right.
            notes.append(
                f"{question_id}: heading '{match.group('ordinal')} ARTICLE' is numbered "
                f"Art. {number} in the source; using {ordinal}"
            )
            number = ordinal
        article_blocks.append((number, block))

    if not article_blocks:
        print(f"ERROR: no articles found for {question_id}", file=sys.stderr)
        return 1

    title, declared, inquiry_points = parse_question_header(header_block, errors)

    all_corrections = json.loads(args.corrections.read_text(encoding="utf-8"))
    corrections = [
        c for c in all_corrections
        if str(c.get("passage", "")).startswith(question_id + ".")
    ]
    applied = []

    articles = []
    passages = []
    for number, block in article_blocks:
        article_id = f"{question_id}.{number}"
        article_title, article_passages = parse_article(block, article_id, errors)
        applied.extend(apply_corrections(article_passages, corrections, errors))
        check_article(article_id, article_passages, errors, notes)
        articles.append({
            "id": article_id,
            "questionID": question_id,
            "number": number,
            "title": article_title,
            "wordCount": word_count(article_passages),
        })
        passages.extend(article_passages)

    known_ids = {p["id"] for p in passages}
    for correction in corrections:
        if correction["passage"] not in known_ids:
            errors.append(f"correction names unknown passage {correction['passage']}")

    numbers = [a["number"] for a in articles]
    if numbers != list(range(1, len(numbers) + 1)):
        errors.append(f"{question_id}: articles are not numbered 1..n: {numbers}")
    if declared != len(articles):
        errors.append(
            f"{question_id}: header declares {declared} articles, found {len(articles)}"
        )
    if inquiry_points != len(articles):
        errors.append(
            f"{question_id}: {inquiry_points} points of inquiry, found {len(articles)} articles"
        )

    print(f"{question_id}  {title}")
    print(
        f"declared {declared}, points of inquiry {inquiry_points}, found {len(articles)}"
    )
    for article in articles:
        own = [p for p in passages if p["articleID"] == article["id"]]
        objections = sum(1 for p in own if p["kind"] == "objection")
        replies = sum(1 for p in own if p["kind"] == "reply")
        answer_paragraphs = sum(len(p["paragraphs"]) for p in own if p["kind"] == "answer")
        print(
            f"  {article['id']}: {objections} objections, {replies} replies, "
            f"{answer_paragraphs} answer paragraphs, {article['wordCount']} words  "
            f"{article['title']}"
        )

    for note in notes:
        print(f"NOTE: {note}")
    for correction in applied:
        print(
            f'CORRECTED: {correction["passage"]}: "{correction["old"]}" -> "{correction["new"]}"'
        )

    if errors:
        print(f"\n{len(errors)} CHECK(S) FAILED:", file=sys.stderr)
        for error in errors:
            print(f"  - {error}", file=sys.stderr)
        return 1

    result = {
        "notes": notes,
        "corrections": applied,
        "source": {
            "file": args.raw.name,
            "sha256": hashlib.sha256(raw_bytes).hexdigest(),
        },
        "question": {
            "id": question_id,
            "partID": args.part,
            "number": args.question,
            "title": title,
            "articleCount": len(articles),
        },
        "articles": articles,
        "passages": passages,
    }
    args.out.parent.mkdir(parents=True, exist_ok=True)
    with args.out.open("w", encoding="utf-8") as handle:
        json.dump(result, handle, indent=2, ensure_ascii=False)
        handle.write("\n")
    print(f"\nAll checks passed. Wrote {args.out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
