`timescale 1ns/1ps

module relu8 (
    input  wire [159:0] sums,
    output wire [ 63:0] activations
);
    genvar f;
    generate
        for (f = 0; f < 8; f = f + 1) begin : channel
            wire signed [19:0] x = sums[f*20+:20];
            wire [19:0] rounded = x + 20'd8;
            assign activations[f*8+:8] = x[19] ? 8'd0 : (|rounded[19:12]) ? 8'd255 : rounded[11:4];
        end
    endgenerate
endmodule

module vmax8 (
    input  wire [63:0] x, y,
    output wire [63:0] z
);
    genvar k;
    generate
        for (k = 0; k < 8; k = k + 1) begin : channel
            wire [7:0] a = x[k*8+:8];
            wire [7:0] b = y[k*8+:8];
            assign z[k*8+:8] = (a > b) ? a : b;
        end
    endgenerate
endmodule

module maxpool2x2 (
    input wire clk, rst, clear, valid_in,
    input wire [63:0] features,
    output reg valid_out,
    output reg [63:0] pooled
);
    reg [2:0] col;
    reg odd_row;
    reg [63:0] left;
    reg [63:0] previous[0:2];
    wire [63:0] pair_max, block_max;
    vmax8 horizontal (
        left,
        features,
        pair_max
    );
    vmax8 vertical (
        previous[col[2:1]],
        pair_max,
        block_max
    );
    always @(posedge clk) begin
        if (rst || clear) begin
            col <= 0;
            odd_row <= 0;
            valid_out <= 0;
        end else begin
            valid_out <= valid_in && odd_row && col[0];
            if (valid_in) begin
                if (!col[0]) left <= features;
                else if (!odd_row) previous[col[2:1]] <= pair_max;
                else pooled <= block_max;
                if (col == 5) begin
                    col <= 0;
                    odd_row <= !odd_row;
                end else col <= col + 1'b1;
            end
        end
    end
endmodule
