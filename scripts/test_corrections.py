"""Tests for apply_corrections. Run: python3 -m unittest scripts/test_corrections.py -v"""
import copy
import json
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from parse_summa import apply_corrections  # noqa: E402

CORRECTIONS_FILE = Path(__file__).resolve().parent / "corrections.json"

PASSAGES = [
    {"id": "Q.1.answer", "paragraphs": ["Every agent acts for a end.", "Water flows downhill."]},
    {"id": "Q.1.reply1", "paragraphs": ["Nothing to see here."]},
]

GOOD = {
    "passage": "Q.1.answer",
    "old": "for a end",
    "new": "for an end",
    "reason": "Typo fixed against another edition.",
}


class ApplyCorrectionsTests(unittest.TestCase):
    def test_good_correction_is_applied_and_returned(self):
        passages = copy.deepcopy(PASSAGES)
        errors = []
        applied = apply_corrections(passages, [GOOD], errors)
        self.assertEqual(errors, [])
        self.assertEqual(applied, [GOOD])
        self.assertEqual(passages[0]["paragraphs"][0], "Every agent acts for an end.")
        self.assertEqual(passages[0]["paragraphs"][1], "Water flows downhill.")

    def test_old_not_found_is_an_error_and_text_unchanged(self):
        passages = copy.deepcopy(PASSAGES)
        errors = []
        bad = dict(GOOD, old="not in the text")
        applied = apply_corrections(passages, [bad], errors)
        self.assertEqual(applied, [])
        self.assertEqual(len(errors), 1)
        self.assertIn("Q.1.answer", errors[0])
        self.assertIn("0", errors[0])
        self.assertEqual(passages, PASSAGES)

    def test_old_found_twice_is_an_error(self):
        passages = copy.deepcopy(PASSAGES)
        passages[0]["paragraphs"] = ["Same words.", "Same words."]
        errors = []
        bad = dict(GOOD, old="Same words", new="Other words")
        applied = apply_corrections(passages, [bad], errors)
        self.assertEqual(applied, [])
        self.assertEqual(len(errors), 1)
        self.assertIn("2", errors[0])
        self.assertEqual(passages[0]["paragraphs"], ["Same words.", "Same words."])

    def test_missing_or_empty_reason_is_an_error(self):
        for bad in (
            {k: v for k, v in GOOD.items() if k != "reason"},
            dict(GOOD, reason=""),
        ):
            passages = copy.deepcopy(PASSAGES)
            errors = []
            applied = apply_corrections(passages, [bad], errors)
            self.assertEqual(applied, [])
            self.assertEqual(len(errors), 1)
            self.assertEqual(passages, PASSAGES)

    def test_unknown_passage_is_ignored(self):
        passages = copy.deepcopy(PASSAGES)
        errors = []
        applied = apply_corrections(passages, [dict(GOOD, passage="Z.9.answer")], errors)
        self.assertEqual((applied, errors), ([], []))

    def test_real_corrections_file_is_well_formed(self):
        entries = json.loads(CORRECTIONS_FILE.read_text(encoding="utf-8"))
        self.assertIsInstance(entries, list)
        self.assertGreater(len(entries), 0)
        for entry in entries:
            for key in ("passage", "old", "new", "reason"):
                self.assertTrue(entry.get(key), f"{entry.get('passage')}: empty {key}")


if __name__ == "__main__":
    unittest.main()
