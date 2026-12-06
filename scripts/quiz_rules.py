"""Mechanical rules for quiz questions (build plan section 5, pipeline step 4).

Pure functions, standard library only. Used by build_content.py and by
check_questions.py. Each problem string starts with the question id.
"""
import re

QUIZ_TYPES = ["says", "means", "argues"]
BANNED_PHRASES = ["all of the above", "none of the above"]
OPINION_PHRASES = ["do you agree", "is aquinas right", "is aquinas correct", "in your opinion"]
MAX_LENGTH_RATIO = 1.5
RARE_WORD_LETTERS = 6


def passage_text(passage):
    return "\n".join(passage["paragraphs"])


def _words(text):
    return set(re.findall(r"[a-z]+", text.lower()))


def check_question(question, passages):
    """Return a list of problems for one question (empty list = passes)."""
    qid = question.get("id", "?")
    problems = []

    def add(message):
        problems.append(f"{qid}: {message}")

    options = question.get("options")
    if not isinstance(options, list):
        options = []
    prompt = question.get("prompt") or ""

    if len(options) != 3:
        add(f"needs exactly 3 options, has {len(options)}")
    correct = question.get("correct")
    if not (isinstance(correct, int) and not isinstance(correct, bool) and correct in (0, 1, 2)):
        add(f"correct must be 0, 1 or 2, got {correct!r}")
    normalized = [str(o).strip().lower() for o in options]
    if len(set(normalized)) != len(normalized):
        add("two options are the same")

    if question.get("type") not in QUIZ_TYPES:
        add(f"type must be one of {', '.join(QUIZ_TYPES)}, got {question.get('type')!r}")

    evidence = question.get("evidence") or {}
    passage = passages.get(evidence.get("passage"))
    if passage is None:
        add(f"evidence passage {evidence.get('passage')!r} does not exist")
    else:
        text = evidence.get("text") or ""
        count = passage_text(passage).count(text) if text else 0
        if count != 1:
            add(f"evidence text found {count} times in {evidence.get('passage')} (need exactly 1): {text[:60]!r}")

    if not prompt.rstrip().endswith("?"):
        add("prompt must end with a question mark")

    haystacks = [prompt] + [str(o) for o in options]
    for phrase in BANNED_PHRASES:
        if any(phrase in h.lower() for h in haystacks):
            add(f"contains banned phrase {phrase!r}")

    for word in ("not", "except"):
        if re.search(rf"\b{word}\b", prompt, re.IGNORECASE):
            add(f"negative question: prompt contains the word {word!r}")

    for phrase in OPINION_PHRASES:
        if phrase in prompt.lower():
            add(f"prompt asks for an opinion ({phrase!r})")

    lengths = [len(str(o)) for o in options]
    if lengths and min(lengths) > 0 and max(lengths) > MAX_LENGTH_RATIO * min(lengths):
        add(f"option lengths too uneven {lengths} (longest may be at most {MAX_LENGTH_RATIO} times the shortest)")
    elif lengths and min(lengths) == 0:
        add("an option is empty")

    if len(options) == 3 and isinstance(correct, int) and correct in (0, 1, 2):
        right = _words(str(options[correct]))
        wrong = [_words(str(o)) for i, o in enumerate(options) if i != correct]
        shared = sorted(
            w for w in _words(prompt) & right
            if len(w) >= RARE_WORD_LETTERS and all(w not in x for x in wrong)
        )
        if shared:
            add(f"the right option repeats a rare prompt word that no wrong option has: {', '.join(shared)}")

    why = (question.get("why") or "").strip()
    if not why:
        add("why is empty")
    elif re.search(r"[.!?]\s+\S", why):
        add("why must be a single sentence")

    return problems


def check_quiz(questions, passages):
    """Check each question, plus: exactly one question of each type."""
    problems = []
    for question in questions:
        problems.extend(check_question(question, passages))
    types = [q.get("type") for q in questions]
    if sorted(map(str, types)) != sorted(QUIZ_TYPES):
        ids = ", ".join(str(q.get("id", "?")) for q in questions)
        problems.append(f"{ids}: needs exactly one question of each type ({', '.join(QUIZ_TYPES)}), has {types}")
    return problems
