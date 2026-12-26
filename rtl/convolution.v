`timescale 1ns/1ps

module mac9 (
    input wire clk,
    input wire [44:0] taps,
    input wire [71:0] weights,
    input wire signed [19:0] bias,
    output reg signed [19:0] result
);
    reg signed [13:0] product [0:8];
    reg signed [19:0] pair_sum[0:4];
    reg signed [19:0] quarter [0:2];
    reg signed [19:0] half_sum, tail;
    function signed [19:0] extend14;
        input signed [13:0] x;
        begin
            extend14 = {{6{x[13]}}, x};
        end
    endfunction
    genvar i;
    generate
        for (i = 0; i < 9; i = i + 1) begin : mult
            wire signed [5:0] x = {1'b0, taps[5*i+:5]};
            wire signed [7:0] k = weights[8*i+:8];
            always @(posedge clk) product[i] <= x * k;
        end
        for (i = 0; i < 4; i = i + 1) begin : pairs
            always @(posedge clk) pair_sum[i] <= extend14(product[2*i]) + extend14(product[2*i+1]);
        end
    endgenerate
    always @(posedge clk) begin
        pair_sum[4] <= extend14(product[8]) + bias;
        quarter[0] <= pair_sum[0] + pair_sum[1];
        quarter[1] <= pair_sum[2] + pair_sum[3];
        quarter[2] <= pair_sum[4];
        half_sum <= quarter[0] + quarter[1];
        tail <= quarter[2];
        result <= half_sum + tail;
    end
endmodule

module conv_bank8 (
    input wire clk, rst, clear, valid_in,
    input wire [44:0] taps,
    input wire [575:0] kernels,
    input wire [159:0] offsets,
    output wire valid_out,
    output wire [159:0] sums
);
    reg [4:0] tag;
    always @(posedge clk)
        if (rst || clear) tag <= 0;
        else tag <= {tag[3:0], valid_in};
    assign valid_out = tag[4];
    genvar f;
    generate
        for (f = 0; f < 8; f = f + 1) begin : filter
            mac9 mac (
                clk,
                taps,
                kernels[72*f+:72],
                offsets[20*f+:20],
                sums[20*f+:20]
            );
        end
    endgenerate
endmodule
