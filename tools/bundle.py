from reference import ROOT


def create():
    design = (ROOT / "EDGE_CNN_all.v").read_text()
    core = design.removeprefix("`timescale 1ns/1ps\n")
    core = core[:core.index("module edge_top")].rstrip() + "\n"
    lab = (ROOT / "virtual/lab_template.tlv").read_text()
    (ROOT / "virtual/EDGE_CNN.tlv").write_text(lab.rstrip() + "\n" + core)

    build = ROOT / "build"
    build.mkdir(exist_ok=True)
    body = lab.split("m5_lab()")[1].split("\\TLV cnn_status")[0]
    ports = """`timescale 1ns/1ps
module lab_test_top(input wire clk, reset, output wire passed, failed,
              output wire [15:0] led);
    wire [6:0] sseg_segment_n;
    wire [7:0] sseg_digit_n;
    wire sseg_decimal_point_n;
    wire [15:0] slideswitch;
    wire [4:0] push;
"""
    (build / "lab_test_top.v").write_text(ports + body + "endmodule\n" + core)


if __name__ == "__main__":
    create()
