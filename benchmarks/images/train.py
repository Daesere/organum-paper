"""Trains the small linear classifier that runs inside Lean, on MNIST training images only, and writes model.json.
Run once, before the lock. Needs numpy.

  python3 benchmarks/images/train.py
"""
import json

import numpy as np

from images import HERE, load

x, y = load("train")
x = np.frombuffer(b"".join(x), np.uint8).reshape(-1, 784)
y = np.array(y)
fit, held = slice(0, 55000), slice(55000, 60000)
xf = (x[fit] / 255).astype(np.float32)
rng = np.random.default_rng(0)
w, b = np.zeros((784, 10), np.float32), np.zeros(10, np.float32)
for epoch in range(12):
    lr, order = 0.3 / (1 + epoch / 3), rng.permutation(55000)
    for i in range(0, 55000, 100):
        j = order[i:i + 100]
        z = xf[j] @ w + b
        p = np.exp(z - z.max(1, keepdims=True))
        p /= p.sum(1, keepdims=True)
        p[np.arange(100), y[fit][j]] -= 1
        w -= lr * (xf[j].T @ p / 100 + 1e-4 * w)
        b -= lr * p.mean(0)
# Adding the same number to a pixel's ten weights changes no answer, so the weights can be made whole and not negative.
s = w - w.min(1, keepdims=True)
k = 255 / s.max()
wi = np.rint(s * k).astype(np.int64)
bi = np.rint((b - b.min()) * k * 255).astype(np.int64)
right = int(((x[held].astype(np.int64) @ wi + bi).argmax(1) == y[held]).sum())
print(f"right on {right} of 5000 training images it was not fitted on")
json.dump({"weights": [bytes(wi[:, c].astype(np.uint8)).hex() for c in range(10)],
           "consts": bi.tolist(), "right_of_5000_held_out": right},
          open(HERE / "model.json", "w"), indent=1)
