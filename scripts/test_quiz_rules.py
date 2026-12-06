"""Tests for quiz_rules. Run: python3 -m unittest scripts/test_quiz_rules.py -v"""
import copy
import json
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from quiz_rules import check_question, check_quiz  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent

PASSAGES = {
    "P.1": {"paragraphs": ["Every agent acts for an end.", "Water flows downhill by nature."]},
}

GOOD = {
    "id": "Q.says",
    "type": "says",
    "prompt": "What does the author conclude about agents?",
    "options": [
        "Every agent acts for some end",
        "Some agents act for no end",
        "Agents never have any goal",
    ],
    "correct": 0,
    "evidence": {"passage": "P.1", "text": "Every agent acts for an end."},
    "why": "The text says each agent acts for an end.",
}


def variant(**changes):
    q = copy.deepcopy(GOOD)
    q.update(changes)
    return q


def mentions(problems, text):
    return any(text in p for p in problems)


class RuleTests(unittest.TestCase):
    def test_good_question_passes(self):
        self.assertEqual(check_question(GOOD, PASSAGES), [])

    def test_problems_start_with_id(self):
        problems = check_question(variant(prompt="Tell me"), PASSAGES)
        self.assertTrue(problems and all(p.startswith("Q.says:") for p in problems))

    def test_three_options(self):
        self.assertTrue(mentions(check_question(variant(options=["a one", "b two"]), PASSAGES), "3 options"))

    def test_correct_index(self):
        self.assertTrue(mentions(check_question(variant(correct=3), PASSAGES), "correct must be"))
        self.assertEqual(check_question(variant(correct=0), PASSAGES), [])

    def test_duplicate_options(self):
        opts = ["Every agent acts for some end", " every agent acts for SOME end ", "Agents never have any goal"]
        self.assertTrue(mentions(check_question(variant(options=opts), PASSAGES), "same"))

    def test_type(self):
        self.assertTrue(mentions(check_question(variant(type="guesses"), PASSAGES), "type must be"))

    def test_evidence_passage_missing(self):
        q = variant(evidence={"passage": "P.9", "text": "x"})
        self.assertTrue(mentions(check_question(q, PASSAGES), "does not exist"))

    def test_evidence_text_not_found_or_repeated(self):
        q = variant(evidence={"passage": "P.1", "text": "no such line"})
        self.assertTrue(mentions(check_question(q, PASSAGES), "0 times"))
        twice = {"P.1": {"paragraphs": ["an end.", "an end."]}}
        q = variant(evidence={"passage": "P.1", "text": "an end."})
        self.assertTrue(mentions(check_question(q, twice), "2 times"))

    def test_prompt_question_mark(self):
        self.assertTrue(mentions(check_question(variant(prompt="What does he say."), PASSAGES), "question mark"))

    def test_banned_phrases(self):
        opts = ["Every agent acts for some end", "Some agents act for no end", "All of the above"]
        self.assertTrue(mentions(check_question(variant(options=opts), PASSAGES), "banned"))
        q = variant(prompt="Is it none of the above?")
        self.assertTrue(mentions(check_question(q, PASSAGES), "banned"))

    def test_negative_questions(self):
        for prompt in ("Which is NOT true of agents?", "Everything except what is an end?"):
            self.assertTrue(mentions(check_question(variant(prompt=prompt), PASSAGES), "negative"))
        # whole word only, and options may contain the words
        opts = ["Every agent acts for some end", "Some agents do not act", "Agents never have any goal"]
        self.assertEqual(check_question(variant(prompt="What is a knot?", options=opts), PASSAGES), [])

    def test_opinion_questions(self):
        q = variant(prompt="Do you agree with the author about agents?")
        self.assertTrue(mentions(check_question(q, PASSAGES), "opinion"))

    def test_option_lengths(self):
        opts = ["Every agent acts for some end", "Some agents act for no end", "No"]
        self.assertTrue(mentions(check_question(variant(options=opts), PASSAGES), "uneven"))

    def test_rare_word_giveaway(self):
        prompt = "What does the author conclude about purposeful agents?"
        leaky = ["Purposeful agents act for ends", "Some agents act for no end", "Agents never have goals"]
        self.assertTrue(mentions(check_question(variant(prompt=prompt, options=leaky), PASSAGES), "rare prompt word"))
        # same word also in a wrong option: fine
        shared = ["Purposeful agents act for ends", "Purposeful agents act for none", "Agents never have goals"]
        self.assertEqual(check_question(variant(prompt=prompt, options=shared), PASSAGES), [])

    def test_why_single_sentence(self):
        self.assertTrue(mentions(check_question(variant(why=""), PASSAGES), "why is empty"))
        self.assertTrue(mentions(check_question(variant(why="One thing. Another thing."), PASSAGES), "single sentence"))
        self.assertEqual(check_question(variant(why="Just one thing!"), PASSAGES), [])


class QuizTests(unittest.TestCase):
    def make_set(self):
        return [variant(id=f"Q.{t}", type=t) for t in ("says", "means", "argues")]

    def test_one_of_each_type(self):
        self.assertEqual(check_quiz(self.make_set(), PASSAGES), [])
        bad = self.make_set()
        bad[2]["type"] = "says"
        self.assertTrue(mentions(check_quiz(bad, PASSAGES), "one question of each type"))

    def test_real_lesson_file_passes(self):
        lesson = json.loads((ROOT / "Content/lessons/I-II.1.json").read_text(encoding="utf-8"))
        parsed = json.loads((ROOT / "scripts/out/I-II.1.json").read_text(encoding="utf-8"))
        passages = {p["id"]: p for p in parsed["passages"]}
        self.assertEqual(len(lesson["articles"]), 8)
        for article in lesson["articles"]:
            self.assertEqual(check_quiz(article["questions"], passages), [], article["id"])


if __name__ == "__main__":
    unittest.main()
