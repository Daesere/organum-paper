"""MAT-READ-5a step 3, code only: 60 numbers (seed 1): 20 from the band-gap table (2104.10991 T3), 20 from other tables, 20 from prose.
A number counts when a read of 4d called it an observation and both reads answered it. Prints the order drawn; bench5a.py takes the
first 20 of each stratum that are not excluded by hand there."""
import random

from words5a import answers, load


def order():
    data = load()
    ans = answers(data)
    strata = {"band-gap table": [], "other tables": [], "prose": []}
    for key, a in ans.items():
        if "observation" not in a["roles"] or len(a["reads"]) < 2:
            continue
        unit = a["reads"]["r1"]["unit"]
        name = "prose" if not a["table"] else "band-gap table" if key[0] == "2104.10991" and unit.startswith("T3r") else "other tables"
        strata[name].append(key)
    rng = random.Random(1)
    return data, ans, {n: rng.sample(sorted(v), len(v)) for n, v in strata.items()}


if __name__ == "__main__":
    data, ans, strata = order()
    seen = {}
    for name, keys in strata.items():
        print(f"######## {name}: {len(keys)} in the pool")
        for n, key in enumerate(keys[:26], 1):
            it = ans[key]["reads"]["r1"]
            if it["table"]:
                print(f"{n}. {key[0]} {key[1]} | {it['number_line'].strip()[:230]}")
                if seen.setdefault((key[0], it["block"]), n) == n:
                    print("     CONTEXT", it["context"][:900].replace("\n", " "))
            else:
                print(f"{n}. {key[0]} {key[1]} = {it['value']!r} :: {it['context'][:420]}")
                print("     what:", it["what"][:200])
