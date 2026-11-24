#!/usr/bin/env python3
"""Build Content/content.json from parsed text and hand-written lesson files.

Lesson files give quotes as exact text. This script turns each quote into a
pointer (passage, start, end) and fails if the text is not found exactly once
in the named passage, so a quote can never drift from the source.

Usage:
    python3 scripts/build_content.py
"""
import json
import random
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PARSED = [ROOT / f"scripts/out/I-II.{number}.json" for number in range(1, 6)]
LESSONS = [ROOT / "Content/lessons/I-II.1.json"]
OUT = ROOT / "Content/content.json"
REVIEW_DIR = ROOT / "docs/review"

FORMAT_VERSION = 1
CONTENT_VERSION = "0.1.0-m1-draft"
QUIZ_TYPES = ["says", "means", "argues"]

errors = []


def passage_text(passage):
    return "\n".join(passage["paragraphs"])


def pointer_for(quote, passages, where):
    passage = passages.get(quote["passage"])
    if passage is None:
        errors.append(f"{where}: unknown passage {quote['passage']}")
        return None
    text = passage_text(passage)
    count = text.count(quote["text"])
    if count != 1:
        errors.append(
            f"{where}: quote found {count} times in {quote['passage']} (need exactly 1): "
            f"{quote['text'][:60]!r}"
        )
        return None
    start = text.index(quote["text"])
    return {"passageID": quote["passage"], "start": start, "end": start + len(quote["text"])}


def find_occurrences(term, article_passages):
    """First whole-word match of the term in each passage of the article."""
    phrases = sorted(term["match"], key=len, reverse=True)
    pattern = re.compile(
        r"(?<![A-Za-z-])(?:" + "|".join(re.escape(p) for p in phrases) + r")(?![A-Za-z-])",
        re.IGNORECASE,
    )
    found = []
    for passage in article_passages:
        match = pattern.search(passage_text(passage))
        if match:
            found.append({
                "termID": term["id"],
                "pointer": {
                    "passageID": passage["id"],
                    "start": match.start(),
                    "end": match.end(),
                },
            })
    return found


def shuffled_options(question):
    """Shuffle the options with a seed fixed by the question id.

    Lesson files list the right answer first, which is easy to write and
    review. The shipped order is stable but not predictable.
    """
    order = list(range(len(question["options"])))
    random.Random(question["id"]).shuffle(order)
    options = [question["options"][i] for i in order]
    return options, order.index(question["correct"])


def main():
    questions, articles, passages_list = [], [], []
    for path in PARSED:
        parsed = json.loads(path.read_text(encoding="utf-8"))
        q = parsed["question"]
        questions.append({**q, "treatiseID": "happiness"})
        articles.extend(parsed["articles"])
        passages_list.extend(parsed["passages"])
    passages = {p["id"]: p for p in passages_list}
    articles_by_id = {a["id"]: a for a in articles}
    for article in articles:
        article["hasLesson"] = False

    terms, occurrences, key_terms, quiz, reading_order, concepts = [], [], [], [], [], []
    review_pages = {}
    for path in LESSONS:
        lesson = json.loads(path.read_text(encoding="utf-8"))
        lesson_terms = {t["id"]: t for t in lesson["terms"]}
        for term in lesson["terms"]:
            terms.append({
                "id": term["id"],
                "latin": term.get("latin"),
                "english": term["english"],
                "definition": term["definition"],
                "example": term.get("example"),
                "sourceQuote": pointer_for(term["quote"], passages, f"term {term['id']}"),
                "conceptID": None,
            })
        for concept in lesson.get("concepts", []):
            if concept["id"] not in lesson_terms:
                errors.append(f"concept {concept['id']} is not a term")
            concepts.append({
                "id": concept["id"],
                "branch": concept["branch"],
                "parentIDs": concept["parents"],
            })
        review = [f"# Review: {lesson['question']} lessons", "", lesson["note"], ""]
        if lesson.get("concepts"):
            review += ["## Mastery tree", "", lesson.get("conceptsNote", ""), ""]
            for concept in lesson["concepts"]:
                parents = ", ".join(concept["parents"]) or "nothing (root)"
                review.append(f"- **{concept['id']}** ({concept['branch']}) builds on {parents}")
            review.append("")
        for entry in lesson["articles"]:
            article = articles_by_id.get(entry["id"])
            if article is None:
                errors.append(f"lesson for unknown article {entry['id']}")
                continue
            article["hasLesson"] = True
            reading_order.append({
                "section": lesson["section"],
                "order": len(reading_order) + 1,
                "articleID": entry["id"],
            })
            own_passages = [p for p in passages_list if p["articleID"] == entry["id"]]
            key_terms.append({"articleID": entry["id"], "termIDs": entry["keyTerms"]})

            review += [f"## {entry['id']}  {article['title']}", "", "### Term cards", ""]
            for term_id in entry["keyTerms"]:
                term = lesson_terms.get(term_id)
                if term is None:
                    errors.append(f"{entry['id']}: unknown key term {term_id}")
                    continue
                found = find_occurrences(term, own_passages)
                if not found:
                    errors.append(f"{entry['id']}: term {term_id} never appears in the article")
                occurrences.extend(found)
                review += [
                    f"**{term['english']}** (*{term.get('latin', '')}*)",
                    "",
                    f"- Definition: {term['definition']}",
                    f"- Example: {term.get('example', '')}",
                    f"- Source line ({term['quote']['passage']}): \"{term['quote']['text']}\"",
                    "- Tappable in: " + ", ".join(
                        f"{o['pointer']['passageID'].split('.')[-1]} "
                        f"(\"...{passage_text(passages[o['pointer']['passageID']])[max(0, o['pointer']['start'] - 25):o['pointer']['end'] + 15]}...\")"
                        for o in found
                    ),
                    "",
                ]

            types = [q["type"] for q in entry["questions"]]
            if sorted(types) != sorted(QUIZ_TYPES):
                errors.append(f"{entry['id']}: needs one question of each type, has {types}")
            review += ["### Quiz", ""]
            for question in entry["questions"]:
                if len(question["options"]) != 3:
                    errors.append(f"{question['id']}: needs exactly 3 options")
                lengths = [len(o) for o in question["options"]]
                if max(lengths) > 1.5 * min(lengths):
                    errors.append(f"{question['id']}: option lengths too uneven {lengths}")
                options, correct_index = shuffled_options(question)
                quiz.append({
                    "id": question["id"],
                    "articleID": entry["id"],
                    "type": question["type"],
                    "prompt": question["prompt"],
                    "options": options,
                    "correctIndex": correct_index,
                    "evidence": pointer_for(question["evidence"], passages, question["id"]),
                    "why": question["why"],
                    "status": "draft",
                    "checker1": None,
                    "checker2": None,
                    "version": 1,
                })
                review += [f"**{question['type'].capitalize()}.** {question['prompt']}", ""]
                for index, option in enumerate(question["options"]):
                    mark = "RIGHT" if index == question["correct"] else "wrong"
                    review.append(f"- [{mark}] {option}")
                review += [
                    "",
                    f"- Source line ({question['evidence']['passage']}): \"{question['evidence']['text']}\"",
                    f"- Why: {question['why']}",
                    "",
                ]
        review_pages[lesson["question"]] = "\n".join(review) + "\n"

    if errors:
        print(f"{len(errors)} ERROR(S):", file=sys.stderr)
        for error in errors:
            print(f"  - {error}", file=sys.stderr)
        return 1

    bundle = {
        "formatVersion": FORMAT_VERSION,
        "contentVersion": CONTENT_VERSION,
        "parts": [{"id": "I-II", "title": "First Part of the Second Part", "order": 2}],
        "treatises": [{
            "id": "happiness",
            "partID": "I-II",
            "title": "Treatise on Happiness",
            "firstQuestion": 1,
            "lastQuestion": 5,
            "hasLessons": True,
        }],
        "questions": questions,
        "articles": articles,
        "passages": passages_list,
        "terms": terms,
        "termOccurrences": occurrences,
        "articleKeyTerms": key_terms,
        "quizQuestions": quiz,
        "readingOrder": reading_order,
        "concepts": concepts,
    }
    OUT.write_text(json.dumps(bundle, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    REVIEW_DIR.mkdir(parents=True, exist_ok=True)
    for question_id, page in review_pages.items():
        (REVIEW_DIR / f"{question_id}.review.md").write_text(page, encoding="utf-8")
    print(
        f"Wrote {OUT.relative_to(ROOT)}: {len(articles)} articles "
        f"({sum(a['hasLesson'] for a in articles)} with lessons), {len(passages_list)} passages, "
        f"{len(terms)} terms, {len(occurrences)} tappable occurrences, {len(quiz)} questions"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
