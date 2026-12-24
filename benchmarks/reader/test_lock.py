"""lock.py refuses while a pinned package (requirements.txt) is missing or another version."""
import sys, unittest, importlib.metadata
sys.path.insert(0, __import__("os").path.dirname(__import__("os").path.abspath(__file__)))
import lock
class T(unittest.TestCase):
    def test_missing(self):
        real = importlib.metadata.version
        def fake(n):
            if n == "pypdf": raise importlib.metadata.PackageNotFoundError(n)
            return real(n)
        importlib.metadata.version = fake
        try: self.assertEqual(lock.pins(), ["pypdf: pinned 6.17.0, installed not installed"])
        finally: importlib.metadata.version = real
    def test_ok(self): self.assertEqual(lock.pins(), [])
if __name__ == "__main__":
    unittest.main()
