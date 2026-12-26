import os

for key in ("OMP_NUM_THREADS", "OPENBLAS_NUM_THREADS", "MKL_NUM_THREADS"):
    os.environ[key] = "1"
from pathlib import Path
import numpy as np
from sklearn.datasets import load_digits
from sklearn.model_selection import train_test_split

ROOT = Path(__file__).resolve().parents[1]


def train():
    x, y = load_digits(return_X_y=True)
    train_idx, test_idx = train_test_split(
        np.arange(len(y)), test_size=0.20, stratify=y, random_state=42
    )
    rng = np.random.default_rng(123)
    tiles = np.lib.stride_tricks.sliding_window_view(
        x.reshape(-1, 8, 8) / 16.0, (3, 3), axis=(1, 2)
    ).reshape(-1, 36, 9)

    grid = np.arange(36).reshape(3, 2, 3, 2).transpose(0, 2, 1, 3).reshape(9, 4)
    tiles = tiles[:, grid].reshape(-1, 36, 9)
    params = [
        rng.normal(0, 0.4, (9, 8)),
        np.full(8, 0.08),
        rng.normal(0, 0.15, (72, 10)),
        np.zeros(10),
    ]
    m, v = [[np.zeros_like(p) for p in params] for _ in range(2)]
    t = 0
    for epoch in range(90):
        lr = 0.009 if epoch < 60 else 0.002
        order = rng.permutation(train_idx)
        for start in range(0, len(order), 64):
            ids = order[start : start + 64]
            batch = tiles[ids].reshape(-1, 9)
            w, b, f, c = params
            a = (batch @ w + b).reshape(-1, 9, 4, 8)
            j = a.argmax(axis=2, keepdims=True)
            pooled = np.take_along_axis(a, j, axis=2).reshape(-1, 72)
            z = np.clip(pooled, 0, 255 / 64)
            score = z @ f + c
            prob = np.exp(score - score.max(axis=1, keepdims=True))
            ds = (prob / prob.sum(axis=1, keepdims=True) - np.eye(10)[y[ids]]) / len(
                ids
            )
            dz = (ds @ f.T) * (pooled > 0) * (pooled < 255 / 64)
            da = np.zeros_like(a)
            np.put_along_axis(da, j, dz.reshape(-1, 9, 1, 8), axis=2)
            da = da.reshape(-1, 8)
            grad = [batch.T @ da + 1e-4 * w, da.sum(0), z.T @ ds + 1e-4 * f, ds.sum(0)]
            t += 1
            for k, g in enumerate(grad):
                m[k] = 0.9 * m[k] + 0.1 * g
                v[k] = 0.999 * v[k] + 0.001 * g * g
                params[k] -= (
                    lr * (m[k] / (1 - 0.9**t)) / (np.sqrt(v[k] / (1 - 0.999**t)) + 1e-8)
                )
                if k in (0, 2):
                    np.clip(params[k], -127 / 64, 127 / 64, out=params[k])
    w, b, f, c = params

    demo = [
        int(np.flatnonzero(y[test_idx] == i)[0]) for i in (7, 2, 0, 9, 4, 1, 8, 5, 3, 6)
    ]
    demo += [i for i in range(len(test_idx)) if i not in demo][:6]
    (ROOT / "build").mkdir(exist_ok=True)
    np.savez_compressed(
        ROOT / "build/digits.npz",
        kernel=np.rint(w.T * 64).astype("i1"),
        cb=np.rint(b * 1024).astype("i4"),
        fc=np.rint(f * 64).astype("i1"),
        fb=np.rint(c * 4096).astype("i4"),
        images=x[test_idx].reshape(-1, 8, 8).astype("u1"),
        labels=y[test_idx].astype("u1"),
        ids=test_idx,
        demo=np.array(demo),
    )
    print(
        f"Trained with {len(train_idx)} samples. Reserved {len(test_idx)} for evaluation."
    )


if __name__ == "__main__":
    train()
    from reference import report

    report()
