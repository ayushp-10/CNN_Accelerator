from pathlib import Path
import subprocess as sp
import sys

root = Path(__file__).resolve().parents[1]


def run(*args):
    sp.run(args, cwd=root, check=True)


for script in ("bundle", "vectors"):
    run(sys.executable, f"tools/{script}.py")
rtl = sorted(str(p.relative_to(root)) for p in (root / "rtl").glob("*.v"))
run("iverilog", "-g2005", "-Wall", "-s", "edge_top", "-tnull", "EDGE_CNN_all.v")
for test, files in [
    ("core", rtl),
    ("board", ["EDGE_CNN_all.v"]),
    ("lab", ["build/lab_test_top.v"]),
]:
    run(
        "iverilog",
        "-g2012",
        "-Wall",
        "-s",
        f"tb_{test}",
        "-o",
        f"build/tb_{test}",
        *files,
        f"tb/tb_{test}.sv",
    )
    run("vvp", f"build/tb_{test}")
