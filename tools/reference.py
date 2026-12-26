from pathlib import Path
import numpy as np

ROOT = Path(__file__).resolve().parents[1]


def load():
    with np.load(ROOT / "model/digits.npz") as archive:
        return {k: archive[k].astype(np.int64) for k in archive.files}


def inference(images, m):
    x = np.asarray(images, dtype=np.int64).reshape(-1, 8, 8)
    assert x.min() >= 0 and x.max() <= 16
    win = np.lib.stride_tricks.sliding_window_view(x, (3, 3), axis=(1, 2))
    win = win.reshape(-1, 6, 6, 9)
    conv = win @ m["kernel"].T + m["cb"]
    act = np.minimum(255, (np.maximum(conv, 0) + 8) // 16)
    pool = act.reshape(-1, 3, 2, 3, 2, 8).max(axis=(2, 4))
    scores = pool.reshape(-1, 72) @ m["fc"] + m["fb"]
    return dict(
        window=win,
        conv=conv,
        relu=act,
        pool=pool,
        scores=scores,
        pred=scores.argmax(axis=1),
    )


def report():
    m = load()
    out = inference(m["images"], m)
    n = len(m["labels"])
    matches = int((out["pred"] == m["labels"]).sum())
    print(
        f"Integer model accuracy on the held-out split = {matches}/{n} ({matches / n:.2%})"
    )
    print("Slot   Switches   Dataset index    Label    Prediction")
    for i, k in enumerate(m["demo"]):
        print(
            f"{i:4}   {i:04b}       {m['ids'][k]:8}     {m['labels'][k]:4}     {out['pred'][k]:4}"
        )
    for key in ["conv", "relu", "pool", "scores"]:
        print(key, out[key].min(), out[key].max())


if __name__ == "__main__":
    report()
