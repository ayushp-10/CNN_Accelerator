import re
from pathlib import Path
import numpy as np

ROOT = Path(__file__).resolve().parents[1]


def unpack(value, count, bits):
    number = int(value, 16)
    mask = (1 << bits) - 1
    sign = 1 << (bits - 1)
    return np.array(
        [(((number >> (i * bits)) & mask) ^ sign) - sign for i in range(count)]
    )


def load():
    archive = ROOT / "build/digits.npz"
    if archive.exists():
        with np.load(archive) as data:
            return {k: data[k].astype(np.int64) for k in data.files}

    from sklearn.datasets import load_digits
    from sklearn.model_selection import train_test_split

    x, y = load_digits(return_X_y=True)
    _, ids = train_test_split(
        np.arange(len(y)), test_size=0.2, stratify=y, random_state=42
    )
    demo = [int(np.flatnonzero(y[ids] == i)[0]) for i in (7, 2, 0, 9, 4, 1, 8, 5, 3, 6)]
    demo += [i for i in range(len(ids)) if i not in demo][:6]

    design = (ROOT / "EDGE_CNN_all.v").read_text()
    values = dict(
        re.findall(
            r"assign\s+(kernels|offsets|fc_bias)\s*=\s*\d+'h([0-9a-fA-F]+)", design
        )
    )
    rows = re.findall(r"lookup\s*=\s*80'h([0-9a-fA-F]+)", design)
    return dict(
        kernel=unpack(values["kernels"], 72, 8).reshape(8, 9),
        cb=unpack(values["offsets"], 8, 20),
        fc=np.stack([unpack(row, 10, 8) for row in rows]),
        fb=unpack(values["fc_bias"], 10, 32),
        images=x[ids].astype(np.int64).reshape(-1, 8, 8),
        labels=y[ids],
        ids=ids,
        demo=np.array(demo),
    )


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
