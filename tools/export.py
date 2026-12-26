from reference import load, ROOT


def pack(values, bits):
    return sum((int(v) & ((1 << bits) - 1)) << (i * bits) for i, v in enumerate(values))


def literal(values, bits):
    n = len(values) * bits
    return f"{n}'h{pack(values, bits):0{(n + 3) // 4}x}"


def rom(name, addr_bits, entries, bits):
    width = len(entries[0]) * bits
    body = "\n".join(
        f"        {addr_bits}'d{i}: lookup = {literal(e, bits)};"
        for i, e in enumerate(entries)
    )
    return f"""
module {name}(input wire [{addr_bits - 1}:0] addr, output wire [{width - 1}:0] data);
    function [{width - 1}:0] lookup;
    input [{addr_bits - 1}:0] address;
    begin
        case (address)
{body}
        default: lookup = {width}'d0;
        endcase
    end
    endfunction
    assign data = lookup(addr);
endmodule
"""


def export():
    m = load()
    assert m["kernel"].shape == (8, 9) and m["fc"].shape == (72, 10)
    assert len(m["demo"]) == 16 and max(abs(m["cb"])) < 2**18
    text = """`timescale 1ns/1ps
module cnn_parameters(output wire [575:0] kernels, output wire [159:0] offsets,
                      output wire [319:0] fc_bias);
"""
    for name, values, bits in [
        ("kernels", m["kernel"].ravel(), 8),
        ("offsets", m["cb"], 20),
        ("fc_bias", m["fb"], 32),
    ]:
        text += f"    assign {name} = {literal(values, bits)};\n"
    text += "endmodule\n"
    text += rom("cnn_fc_rom", 7, m["fc"], 8)
    text += "\n"
    text += rom("cnn_image_rom", 4, m["images"][m["demo"]].reshape(16, 64), 5)
    source = ROOT / "EDGE_CNN_all.v"
    design = source.read_text()
    datapath = design[design.index("module window3x3"):]
    source.write_text(text.rstrip() + "\n\n" + datapath)


if __name__ == "__main__":
    export()
