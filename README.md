# CNN Accelerator for EDGE Artix-7

A fixed-point CNN accelerator designed in Verilog for the EDGE Artix-7 FPGA. It classifies 8 × 8 grayscale images of handwritten digits. I used Vivado 2022.2 for behavioral simulation and Virtual FPGA Lab for the virtual board demonstration.

## Architecture

| Stage | Output |
| --- | --- |
| Sliding window and eight 3 × 3 convolution filters | 6 × 6 × 8 signed sums |
| ReLU and requantization | 8-bit activations |
| 2 × 2 max pooling, stride 2 | 3 × 3 × 8 features |
| Fully connected layer | Ten signed 32-bit scores |
| Argmax | Predicted digit from 0 to 9 |

The core accepts one pixel per clock and finishes in 154 clocks when the input stream has no gaps. The trained weights, biases and sample images are stored in ROM.

![RTL schematic](screenshots/rtl_schematic.png)

## Simulation results

The RTL matched the NumPy reference at every stage for 380 inputs, including 20 stress patterns. The model classified 353 of 360 held-out images correctly (98.06%).

[Simulation waveform](screenshots/simulation_waveform.png) · [Testbench output](screenshots/testbench_results.png) · [Synthesis check](reports/synthesis.txt)

## Vivado synthesis results

A separate Vivado 2022.2 run targeting the XC7Z020 used **zero DSP blocks**. The EDGE Artix-7 demonstration used a virtual board.

| Parameter | Result |
| --- | ---: |
| LUTs | 4,732 |
| Flip-flops | 3,302 |
| DSP blocks | 0 |
| Block RAM | 0 |
| Clock constraint | 90 MHz |
| Worst negative slack | +0.272 ns |
| Estimated power | 141 mW |

## Virtual FPGA demonstration

The four switches select a sample from ROM. The seven-segment display shows the prediction on the virtual EDGE board.

| Slot 0 · digit 7 | Slot 1 · digit 2 | Slot 2 · digit 0 |
| --- | --- | --- |
| ![Prediction 7](screenshots/prediction_7.png) | ![Prediction 2](screenshots/prediction_2.png) | ![Prediction 0](screenshots/prediction_0.png) |
| LED `0x8807` | LED `0x8042` | LED `0x8010` |

## Run

- **Vivado 2022.2** — Run `vivado -mode batch -source vivado/create_project.tcl` from the repository root. Open the project, add `tb/quick_demo.v` as a simulation source, select `quick_demo` as the simulation top and run for 10 µs.
- **Virtual FPGA Lab** — Paste [EDGE_CNN.tlv](virtual/EDGE_CNN.tlv) into [Makerchip](https://www.makerchip.com/sandbox/), set `DEMO_SLOT` to 0, 1 or 2, simulate for 200 clocks and open VIZ. For the offline demo, open `virtual/EDGE_CNN_Board.html` locally.
- **Regression** — With Icarus Verilog installed, run `python -m pip install -r tools/requirements.txt` and then `python tools/test.py`.

All 16 RTL modules are in [EDGE_CNN_all.v](EDGE_CNN_all.v).

Digit images adapted from E. Alpaydin and C. Kaynak, [UCI Optical Recognition of Handwritten Digits](https://doi.org/10.24432/C50P49), via scikit-learn, under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
