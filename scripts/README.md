# Text pipeline scripts

## Source

Part I-II comes from Project Gutenberg eBook #17897 (English Dominican Province translation), saved as `scripts/raw/pg17897.txt`. The raw folder is not committed and the file is never edited by hand.

- Fetched 2026-11-24 from Gutenberg's mirror, because gutenberg.org was down for maintenance: `https://gutenberg.pglaf.org/1/7/8/9/17897/17897.txt`
- sha256: `0f4dd4447dc604fe18f5d4b308b4c2458103263dc7fa3f07b6b05c744d2c4f76`

## Parse one question

    python3 scripts/parse_summa.py scripts/raw/pg17897.txt --part I-II --question 1 --out scripts/out/I-II.1.json

The script checks itself and writes nothing if a check fails:

- The article count in the question's "(In N Articles)" line, the number of points of inquiry, and the number of articles found all agree.
- Every article has one answer, one "on the contrary", and objections numbered 1..n. Replies must be in order and each must answer a real objection.
- Where Aquinas gives no separate reply to an objection (I-II.1.8 answers all three inside the answer), the script prints a NOTE and records it in the output. That is the text, not a parsing fault.
- A labelled passage starts a new paragraph even when the raw file has no blank line before it (I-II.1.2, Reply Obj. 3).

The whole Treatise on Happiness (Questions 1 to 5, 40 articles) parses with all checks passing. What the script had to cope with:

- I-II.2: the sixth article's heading is numbered "Art. 5" in the source. The script trusts the word ("SIXTH") and prints a NOTE.
- I-II.4.4: the reply to objection 1 is a bracketed restoration by the Gutenberg volunteer, "[Reply Obj. 1: ...]". It is kept as the reply, without the brackets.
- I-II.1.8, 3.2 (objections 5 and 6) and 5.8 (objection 1): Aquinas answers these inside the answer and gives no separate reply.

## Corrections

`scripts/corrections.json` is a list of fixes the parser applies after it splits a question into passages. The raw Gutenberg file stays untouched. Each entry has four keys: `passage` (the passage id), `old` (text to find), `new` (replacement text) and `reason` (why, with the source). `old` must occur exactly once in the passage, otherwise the parser reports an error and writes nothing. Applied corrections are printed as `CORRECTED:` lines and recorded under `corrections` in the output JSON.

- I-II.3.5.answer: restores "in contemplation, but secondarily," (New Advent).
- I-II.4.5.answer: "keenness of perfection" becomes "keenness of perception" (New Advent; not checked against the Latin).

## Known gaps (to settle in Milestone 2)

- Passage labels ("Objection 1:", "I answer that,") are stripped from the stored text. Inline italics are still marked with underscores, as in the raw file.
- Square-bracket editor's corrections from the Gutenberg volunteer are kept as they are.
- Some articles elsewhere in the Summa lack an "on the contrary" or combine replies ("Reply Obj. 1 and 2"). The checks will flag those; the parser does not handle them yet.
- Cross-checked against New Advent (see `docs/review/text-crosscheck.md`); not against CCEL or the Latin.

## Quiz checks

`quiz_rules.py` holds the mechanical rules for quiz questions (build plan section 5, pipeline step 4): three options, a valid answer index, no duplicate options, question type, evidence quote found exactly once, prompt ends with "?", no "all/none of the above", no "not"/"except" in the prompt, no opinion questions, option lengths within 1.5 times, the right option does not repeat a rare (6+ letter) prompt word, and a one-sentence "why". A quiz set must have one question of each type. The content build runs these and fails on any problem.

Check draft questions before human review (read-only, exits 1 on any problem):

    python3 scripts/check_questions.py Content/lessons/I-II.1.json

Run the tests:

    python3 -m unittest scripts/test_quiz_rules.py -v
