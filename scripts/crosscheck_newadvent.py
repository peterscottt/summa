#!/usr/bin/env python3
"""SUM-28: cross-check our parsed Gutenberg text (scripts/out/I-II.N.json, Q1-5)
against New Advent's copy of the same translation (scripts/raw/newadvent/200N.htm).

Run:  python3 -I scripts/crosscheck_newadvent.py
Writes docs/review/text-crosscheck.md. Exits non-zero if the self-check fails.
Standard library only. The New Advent files are untrusted data: they are only
read as text and parsed with regular expressions, never executed.
"""
import argparse
import difflib
import html
import json
import re
import sys
import unicodedata
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent

# ---------------------------------------------------------------- extraction

LABEL_RE = re.compile(
    r"^\s*(?:"
    r"reply\s+to\s+objection\s+\d+\s*[.:]?"
    r"|objection\s+\d+\s*[.:]?"
    r"|reply\s+obj\.?\s*\d+\s*[.:]?"
    r"|obj\.?\s*\d+\s*[.:]?"
    r"|on\s+the\s+contrary\s*[,.:]?"
    r"|i\s+answer\s+that\s*[,.:]?"
    r")\s*",
    re.I,
)


def strip_label(text):
    return LABEL_RE.sub("", text, count=1)


def html_to_text(fragment):
    fragment = re.sub(r"<br\s*/?>", " ", fragment, flags=re.I)
    fragment = re.sub(r"<[^>]+>", "", fragment)
    return html.unescape(fragment).replace("\xa0", " ")


def parse_newadvent(path):
    """Return {article_number: [paragraph text, ...]} (labels still present)."""
    s = Path(path).read_text(encoding="utf-8", errors="replace")
    heads = list(re.finditer(r'<h2 id="article(\d+)">(.*?)</h2>', s, re.S))
    out = {}
    for k, m in enumerate(heads):
        end = heads[k + 1].start() if k + 1 < len(heads) else len(s)
        body = s[m.end():end]
        paras = []
        for pm in re.finditer(r"<p>(.*?)</p>", body, re.S):
            t = " ".join(html_to_text(pm.group(1)).split())
            if t:
                paras.append(t)
        title = " ".join(html_to_text(m.group(2)).split())
        out[int(m.group(1))] = {"title": title, "paras": paras}
    return out


# --------------------------------------------------------------- normalising

def tokenize(text):
    """Return list of (token, in_paren) for one paragraph (labels already gone)."""
    text = unicodedata.normalize("NFKD", text)
    text = "".join(c for c in text if not unicodedata.combining(c))
    text = text.lower()
    text = text.replace("&", " ")
    text = re.sub(r"[‘’ʼ'`]", "", text)  # apostrophes vanish: man's -> mans
    text = text.replace("_", "")
    toks = []
    depth = 0
    for m in re.finditer(r"[a-z0-9]+|[()\[\]]|[^a-z0-9()\[\]]+", text):
        piece = m.group(0)
        if piece in "([":
            depth += 1
        elif piece in ")]":
            depth = max(0, depth - 1)
        elif piece[0].isalnum():
            toks.append((piece, depth > 0))
    return toks


# ------------------------------------------------------------ minor classing

ROMAN = re.compile(r"^(?:xl|x{0,3})(?:ix|iv|v?i{0,3})$")
CITE_WORDS = set("""
a aa art arts article articles q qq qu quest question questions ad obj objs cap chap ch
lib bk book books ep epist serm sermo hom homil ps psalm sup tract text com comm comment
dist contra cf ibid loc cit nn seq sqq vers vv ver i ii iii iv
""".split())

FUNC_SAFE = set("""the a an of to in on at by for from with as is are was were be been it its
this these those which who""".split())
FUNC_LOOSE = FUNC_SAFE | set("and or but so then thus also hence yet there if than that".split())


def is_num_or_roman(t):
    return t.isdigit() or bool(ROMAN.match(t))


def is_cite_token(t):
    return is_num_or_roman(t) or t in CITE_WORDS


def spell_norm(t):
    t = re.sub(r"our(s|ed|ing|able|ably)?$", lambda m: "or" + (m.group(1) or ""), t)
    t = re.sub(r"is(e|ed|es|ing|ation|ations)$", lambda m: "iz" + m.group(1), t)
    t = re.sub(r"yse(d|s)?$", lambda m: "yze" + (m.group(1) or ""), t)
    t = re.sub(r"(ae|oe)", "e", t)
    t = re.sub(r"ence$", "ense", t)
    t = re.sub(r"ogue$", "og", t)
    t = re.sub(r"ll(ed|ing|er)$", lambda m: "l" + m.group(1), t)
    return t


CITE_PHRASE = set("the first second third part suppl supplement reply to objection and aa qq".split())
CITE_KEY = set("ad q qq a aa i ii part reply objection suppl".split())
ALIASES = {frozenset(("ecclus", "sirach")), frozenset(("mk", "mark")), frozenset(("coelo", "coel"))}


def minor_reason(a, b, a_par, b_par, cls, nxt=None):
    """a = our words, b = their words (lists). nxt = our word after the block.
    Return a reason string or None."""
    # book abbreviation vs full name right before a chapter number
    if len(a) == 1 and len(b) == 1 and nxt is not None and nxt.isdigit():
        x, y = a[0], b[0]
        if (len(min(x, y, key=len)) >= 2 and (x.startswith(y) or y.startswith(x))) or frozenset((x, y)) in ALIASES:
            return "citation form"
    # cross-reference worded differently: "ad 3" / "the first part q" vs "reply to objection" / "i"
    allw0 = a + b
    if allw0 and all(is_cite_token(t) or t in CITE_PHRASE for t in allw0) \
            and any(t in CITE_KEY or is_num_or_roman(t) for t in allw0):
        return "citation form"
    # spelling / spacing variant: same letters once joined
    if a and b:
        ja, jb = "".join(a), "".join(b)
        if len(a) <= 3 and len(b) <= 3 and (ja == jb or "".join(map(spell_norm, a)) == "".join(map(spell_norm, b))):
            return "spelling variant"
    # citation written differently
    allw = a + b
    if allw:
        if all(is_cite_token(t) for t in allw) and any(
                is_num_or_roman(t) or t in ("q", "qq", "a", "aa", "art", "article", "articles", "ad") for t in allw):
            return "citation form"
        # inside a parenthesis on every side that has words, small abbreviation differences
        if (not a or all(a_par)) and (not b or all(b_par)):
            ordinary_a = [t for t in a if not is_cite_token(t)]
            ordinary_b = [t for t in b if not is_cite_token(t)]
            if len(ordinary_a) <= 2 and len(ordinary_b) <= 2:
                # abbreviation vs full form (prefix), or one side only digits/cite words
                if not ordinary_a or not ordinary_b:
                    if all(is_cite_token(t) or len(t) <= 4 for t in allw):
                        return "citation form"
                elif all(any(x.startswith(y) or y.startswith(x) for y in ordinary_b) for x in ordinary_a):
                    return "citation form"
    # one or two function words
    if len(a) <= 2 and len(b) <= 2:
        if cls == "CHANGED":
            if all(t in FUNC_SAFE for t in allw):
                return "function words"
        elif all(t in FUNC_LOOSE for t in allw):
            return "function words"
    return None


# ------------------------------------------------------------------- compare

def ours_stream(passages):
    words, pids, pars = [], [], []
    for p in passages:
        for para in p["paragraphs"]:
            for t, ip in tokenize(strip_label(para)):
                words.append(t)
                pids.append(p["id"])
                pars.append(ip)
    return words, pids, pars


def theirs_stream(paras):
    words, pars = [], []
    for para in paras:
        for t, ip in tokenize(strip_label(para)):
            words.append(t)
            pars.append(ip)
    return words, pars


def slide_left(ours, theirs, i1, i2, j1, j2):
    """For pure insert/delete blocks, slide to the leftmost equivalent position."""
    if i1 == i2:  # insertion: block is theirs[j1:j2]
        while j1 > 0 and i1 > 0 and theirs[j2 - 1] == ours[i1 - 1] and theirs[j1 - 1] == ours[i1 - 1] and False:
            pass
        while i1 > 0 and j1 > 0 and theirs[j2 - 1] == theirs[j1 - 1] and ours[i1 - 1] == theirs[j2 - 1]:
            i1 -= 1; i2 -= 1; j1 -= 1; j2 -= 1
    elif j1 == j2:  # deletion: block is ours[i1:i2]
        while i1 > 0 and j1 > 0 and ours[i2 - 1] == ours[i1 - 1] and theirs[j1 - 1] == ours[i2 - 1]:
            i1 -= 1; i2 -= 1; j1 -= 1; j2 -= 1
    return i1, i2, j1, j2


def compare_article(ours, pids, opar, theirs, tpar):
    sm = difflib.SequenceMatcher(None, ours, theirs, autojunk=False)
    diffs = []
    for tag, i1, i2, j1, j2 in sm.get_opcodes():
        if tag == "equal":
            continue
        if tag == "insert":
            cls = "MISSING_IN_OURS"
        elif tag == "delete":
            cls = "EXTRA_IN_OURS"
        else:
            cls = "CHANGED"
        if tag in ("insert", "delete"):
            i1, i2, j1, j2 = slide_left(ours, theirs, i1, i2, j1, j2)
        a, b = ours[i1:i2], theirs[j1:j2]
        reason = minor_reason(a, b, opar[i1:i2], tpar[j1:j2], cls,
                              ours[i2] if i2 < len(ours) else None)
        pid = pids[i1 - 1] if (i1 > 0 and i1 == i2) else (pids[i1] if i1 < len(pids) else pids[-1])
        diffs.append({
            "cls": cls, "pid": pid, "ours": a, "theirs": b,
            "before": ours[max(0, i1 - 10):i1], "after": ours[i2:i2 + 10],
            "minor": reason,
        })
    return diffs


# -------------------------------------------------------------------- report

CLASSES = ["MISSING_IN_OURS", "EXTRA_IN_OURS", "CHANGED"]


def fmt(ws):
    return " ".join(ws) if ws else "(nothing)"


def build_report(rows, diffs, compared):
    L = []
    L.append("# Text cross-check: Gutenberg parse vs New Advent (I-II Questions 1-5)\n")
    L.append("Generated by `scripts/crosscheck_newadvent.py` (SUM-28). Both texts are the same translation "
             "(Fathers of the English Dominican Province); this finds where the two editions differ. "
             "Nothing has been corrected yet. Words are shown normalised (lowercase, no punctuation, "
             "apostrophes dropped, hyphens and `&` as spaces), so a difference at \"mans\" means \"man's\". "
             "\"Ours\" is the Gutenberg parse; \"theirs\" is New Advent. Which edition is right is not decided here.\n")
    L.append("## Summary\n")
    L.append("| Question | Articles compared | check: missing in ours | check: extra in ours | check: changed | minor: missing | minor: extra | minor: changed |")
    L.append("|---|---|---|---|---|---|---|---|")
    tot = [0] * 6
    for q in sorted(compared):
        c = [0] * 6
        for d in diffs[q]:
            k = CLASSES.index(d["cls"]) + (3 if d["minor"] else 0)
            c[k] += 1
        tot = [x + y for x, y in zip(tot, c)]
        L.append(f"| I-II.{q} | {compared[q]} | " + " | ".join(map(str, c)) + " |")
    L.append(f"| Total | {sum(compared.values())} | " + " | ".join(map(str, tot)) + " |\n")

    alld = [d for q in sorted(diffs) for d in diffs[q]]
    checks = [d for d in alld if not d["minor"]]
    minors = [d for d in alld if d["minor"]]
    L.append("## Differences to check\n")
    L.append(f"{len(checks)} differences, grouped by passage. Within a passage: MISSING_IN_OURS first, longest first.\n")
    byp = {}
    for d in checks:
        byp.setdefault(d["pid"], []).append(d)
    order = {c: i for i, c in enumerate(CLASSES)}
    for pid in sorted(byp, key=lambda p: [int(x) if x.isdigit() else x for x in re.split(r"[.]", p.replace("I-II", "0"))]):
        L.append(f"### {pid}\n")
        for d in sorted(byp[pid], key=lambda d: (order[d["cls"]], -max(len(d["ours"]), len(d["theirs"])))):
            L.append(f"- **{d['cls']}** ({max(len(d['ours']), len(d['theirs']))} words)")
            L.append(f"  - context: ...{fmt(d['before'])} **[HERE]** {fmt(d['after'])}...")
            L.append(f"  - ours: `{fmt(d['ours'])}`")
            L.append(f"  - theirs: `{fmt(d['theirs'])}`")
        L.append("")
    L.append("## Minor differences\n")
    L.append(f"{len(minors)} differences judged citation form, spelling variant, or one to two function words.\n")
    for d in minors:
        L.append(f"- {d['pid']} {d['cls']} ({d['minor']}): ours `{fmt(d['ours'])}` / theirs `{fmt(d['theirs'])}`")
    L.append("")
    return "\n".join(L)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out-dir", default=str(HERE / "out"))
    ap.add_argument("--raw-dir", default=str(HERE / "raw" / "newadvent"))
    ap.add_argument("--report", default=str(ROOT / "docs" / "review" / "text-crosscheck.md"))
    args = ap.parse_args()

    diffs, compared, expected = {}, {}, 0
    for q in range(1, 6):
        data = json.loads((Path(args.out_dir) / f"I-II.{q}.json").read_text(encoding="utf-8"))
        na = parse_newadvent(Path(args.raw_dir) / f"200{q}.htm")
        diffs[q], compared[q] = [], 0
        for art in data["articles"]:
            expected += 1
            n = art["number"]
            if n not in na or not na[n]["paras"] or not na[n]["title"].startswith(f"Article {n}"):
                print(f"NO MATCH for {art['id']}", file=sys.stderr)
                continue
            passages = [p for p in data["passages"] if p["articleID"] == art["id"]]
            passages.sort(key=lambda p: p["order"])
            ours, pids, opar = ours_stream(passages)
            theirs, tpar = theirs_stream(na[n]["paras"])
            compared[q] += 1
            diffs[q].extend(compare_article(ours, pids, opar, theirs, tpar))

    report = build_report(None, diffs, compared)
    Path(args.report).parent.mkdir(parents=True, exist_ok=True)
    Path(args.report).write_text(report, encoding="utf-8")

    problems = []
    if sum(compared.values()) != 40 or expected != 40:
        problems.append(f"matched {sum(compared.values())} of {expected} articles (need 40)")
    detector = [d for d in diffs[4] if d["pid"] == "I-II.4.4.reply1" and d["cls"] == "EXTRA_IN_OURS"
                and not d["minor"]]
    if not detector:
        problems.append("detector check failed: no check-class EXTRA_IN_OURS difference in I-II.4.4.reply1")
    for q, pid in ((3, "I-II.3.5.answer"), (4, "I-II.4.5.answer")):
        left = [d for d in diffs[q] if d["pid"] == pid and not d["minor"]]
        if left:
            problems.append(f"correction did not hold: {len(left)} check-class difference(s) remain in {pid}")
    n_check = sum(1 for q in diffs for d in diffs[q] if not d["minor"])
    n_minor = sum(1 for q in diffs for d in diffs[q] if d["minor"])
    if problems:
        print("SELF-CHECK FAILED: " + "; ".join(problems), file=sys.stderr)
        print(f"wrote {args.report}: {n_check} check, {n_minor} minor")
        return 1
    print(f"OK: 40/40 articles matched, detector still works (4.4 reply 1), corrected 3.5 and 4.5 answers clean; {n_check} check, {n_minor} minor; wrote {args.report}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
