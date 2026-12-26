#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p build
: "${YOSYS_DATDIR:=$(yosys-config --datdir)}"
python3 tools/vectors.py
yosys -Q -T -s tools/gate.ys > build/mapping.log
iverilog -g2012 -s tb_mapped -o build/mapped "$YOSYS_DATDIR/xilinx/cells_sim.v" build/edge_mapped.v tb/tb_mapped.sv
vvp build/mapped
