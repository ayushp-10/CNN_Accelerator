import numpy as np
from reference import ROOT, load, inference
from export import pack


def emit(name, values, bits):
    values = np.asarray(values)
    width = (values.shape[1] * bits + 3) // 4
    with (ROOT / "build" / f"{name}.hex").open("w") as f:
        for row in values:
            f.write(f"{pack(row, bits):0{width}x}\n")


if __name__ == "__main__":
    (ROOT / "build").mkdir(exist_ok=True)
    m = load()
    rng = np.random.default_rng(9)
    extra = np.concatenate(
        [
            np.zeros((1, 8, 8), int),
            np.full((1, 8, 8), 16),
            (np.indices((8, 8)).sum(axis=0) % 2 * 16)[None],
            np.eye(8, dtype=int)[None] * 16,
            rng.integers(0, 17, (16, 8, 8)),
        ]
    )
    x = np.concatenate([m["images"], extra])
    o = inference(x, m)
    emit("frames", x.reshape(-1, 64), 5)
    emit("labels", m["labels"][:, None], 4)
    for key, lanes, bits in [
        ("window", 9, 5),
        ("conv", 8, 20),
        ("relu", 8, 8),
        ("pool", 8, 8),
        ("scores", 10, 32),
        ("pred", 1, 4),
    ]:
        emit(key, o[key].reshape(-1, lanes), bits)
    emit("board_pred", o["pred"][m["demo"], None], 4)
    emit("board_scores", o["scores"][m["demo"]], 32)
