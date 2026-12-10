"""The reading library: model-written files `Reading/<module>.lean` compiled to modules next to the public
library, in a fixed order (sources first, then the papers by layer and rank). The files are the library the
model sees (as `-- FILE: Reading/<module>.lean` after the public library) and can `import Reading.<module>`."""
import json, os, re, shutil, subprocess
from pathlib import Path


class Lib:
    def __init__(self, root, package):
        self.root, self.package = Path(root), Path(package)
        (self.root / "Reading").mkdir(parents=True, exist_ok=True)
        self.index = self.root / "order.json"
        self.entries = json.loads(self.index.read_text()) if self.index.exists() else []

    # -- files
    def path(self, module):
        return self.root / "Reading" / f"{module}.lean"

    def text(self, module):
        return self.path(module).read_text()

    def modules(self):
        return [e["module"] for e in self.entries]

    def order(self):
        return {m: i for i, m in enumerate(self.modules())}

    def text_before(self, layer):
        """The files of every entry in an earlier layer (sources are layer 0), as the model is shown them."""
        return "\n\n".join(f"-- FILE: Reading/{e['module']}.lean\n{self.text(e['module'])}"
                           for e in self.entries if e["layer"] < layer)

    def imports(self, module):
        return re.findall(r"^import Reading\.(\w+)", self.text(module), re.M)

    # -- compiling
    def env(self):
        e = dict(os.environ)
        e["LEAN_PATH"] = str(self.root) + (":" + e["LEAN_PATH"] if e.get("LEAN_PATH") else "")
        return e

    def build(self, module):
        f = self.path(module)
        p = subprocess.run(["lake", "env", "lean", "-R", str(self.root), "-o", str(f.with_suffix(".olean")), str(f)],
                           cwd=self.package, capture_output=True, text=True, env=self.env())
        return p.returncode == 0, (p.stdout + p.stderr)

    def add(self, entry, lean):
        """Write, compile and register one file; on a compile failure nothing is kept."""
        self.path(entry["module"]).write_text(lean)
        ok, msg = self.build(entry["module"])
        if not ok:
            self.path(entry["module"]).unlink()
            return False, msg
        self.entries.append(entry)
        self.save()
        return True, ""

    def save(self):
        self.index.write_text(json.dumps(self.entries, indent=1) + "\n")

    def dependents(self, module):
        """Modules after `module` in the order that import it, directly or not, in order."""
        out, seen = [], {module}
        for m in self.modules():
            if m not in seen and any(i in seen for i in self.imports(m)):
                seen.add(m); out.append(m)
        return out

    # -- snapshots
    def backup(self, dest):
        shutil.rmtree(dest, ignore_errors=True); shutil.copytree(self.root, dest)

    def restore(self, src):
        shutil.rmtree(self.root); shutil.copytree(src, self.root)
        self.entries = json.loads(self.index.read_text())
