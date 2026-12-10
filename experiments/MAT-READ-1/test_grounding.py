import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
import grounding as G

TEXT = """1 Intro
Nothing here 0.5 eV.
2 Methods
We compute Nd2Fe14B.
2.2 Stability
The formation energy of Nd 2 Fe 14 B is -0.057 eV/atom, 1.4 x 10 -4 hull.
3 Results
Gap 4.21 eV for Si."""


def test_grounding_and_altered():
    src = [{"id": 1, "locator": "arXiv:1, Section 2.2"}]
    o = {"name": "a", "doc": "Formation energy of Nd2Fe14B.", "feat": "{ }", "v": -57, "source": 1}
    r = G.check_record(TEXT, src, o)
    assert r["grounded"] and r["span"] == "locator" and r["compound"] and r["altered_caught"]
    assert not G.check_record(TEXT, src, o | {"v": -58})["grounded"]
    assert not G.check_record(TEXT, src, o | {"doc": "Gap of Nd2Fe14B"} | {"v": 421})["grounded"]  # 4.21 is in Section 3, not 2.2
    assert G.check_record(TEXT, [{"id": 1, "locator": "Section 3"}], o | {"v": 421, "doc": "gap of Si2"})["value"]
    assert G.check_record(TEXT, [], o | {"v": -57, "doc": "of GeO"})["compound"] is False
    assert G.altered(-57) == [-54, -60] and G.altered(12640) == [12670, 12610]
