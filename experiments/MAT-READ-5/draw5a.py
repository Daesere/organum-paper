"""MAT-READ-5a step 2, code only: 40 numbers (seed 0) on which 4d's samples disagree on a slot word, 10 each from (paper, table or
prose); a number counts when a read called it an observation. Writes draw5a.txt in the data folder, for reading by hand."""
import collections
import random

from words5a import DATA, SLOTS, answers, load, split_slots

data = load()
ans = answers(data)
pool = {key: a for key, a in ans.items() if "observation" in a["roles"] and split_slots(a)}
strata = collections.defaultdict(list)
for key, a in pool.items():
    strata[(key[0], a["table"])].append(key)
print("observations", sum("observation" in a["roles"] for a in ans.values()), "; with a split slot", len(pool))
print({k: len(v) for k, v in strata.items()})
print("split per slot", {s: sum(s in split_slots(a) for a in pool.values()) for s in SLOTS})
rng = random.Random(0)
pick = [x for k in sorted(strata) for x in rng.sample(sorted(strata[k]), min(10, len(strata[k])))]
ctx_seen, word_seen, out = {}, {}, []
for i, key in enumerate(pick, 1):
    a = ans[key]
    it = a["reads"].get("r1") or a["reads"]["r2"]
    out.append(f"\n=== {i}. {key[0]} {key[1]} ({'table' if a['table'] else 'prose'}) block {it['block']}")
    ref = ctx_seen.setdefault((key[0], it["context"]), i)
    out.append(it["context"][:2600] if ref == i else f"[context as {ref}] row: " + it["context"].split("\n")[0][-300:])
    out.append(it["number_line"] + " | what: " + it["what"])
    for s in split_slots(a):
        c = collections.Counter(a[s])
        out.append(f"  {s}: " + "; ".join(f"{w} x{n}" for w, n in c.most_common()) + f"  (final r1/r2: {' / '.join(a['final'][s])})")
        for w in c:
            word_seen.setdefault(w, []).append(i)
(DATA / "draw5a.txt").write_text("\n".join(out) + "\n")
lines = {ln.split(" | ")[1]: ln for ln in data["index"].splitlines()}
(DATA / "draw5a_words.txt").write_text("\n".join(f"{w} <- {sorted(set(v))} :: {lines.get(w, '(not in index)')[:520]}" for w, v in sorted(word_seen.items())) + "\n")
(DATA / "draw5a.json").write_text(__import__("json").dumps([list(x) for x in pick]))
print(len(pick), "drawn;", len(word_seen), "competing words;", sum(map(len, out)), "chars")
