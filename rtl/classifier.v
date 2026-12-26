`timescale 1ns/1ps

module feature_store (
    input wire clk, wr_en,
    input wire [3:0] wr_index,
    input wire [63:0] wr_data,
    input wire [6:0] rd_index,
    output wire [7:0] value
);
    reg [63:0] cells[0:8];
    always @(posedge clk) if (wr_en) cells[wr_index] <= wr_data;
    wire [63:0] group_data = cells[rd_index[6:3]];
    assign value = group_data[rd_index[2:0]*8+:8];
endmodule

module dense10 (
    input wire clk, rst, clear, enable,
    input wire [7:0] feature,
    input wire [79:0] weights,
    input wire [319:0] biases,
    output wire [319:0] scores
);
    reg product_valid;
    always @(posedge clk)
        if (rst || clear) product_valid <= 0;
        else product_valid <= enable;
    genvar c;
    generate
        for (c = 0; c < 10; c = c + 1) begin : lane
            wire signed [ 8:0] x = {1'b0, feature};
            wire signed [ 7:0] w = weights[c*8+:8];
            reg signed  [16:0] product;
            reg signed  [31:0] total;
            always @(posedge clk) begin
                if (enable) product <= x * w;
                if (rst || clear) total <= biases[c*32+:32];
                else if (product_valid) total <= total + $signed({{15{product[16]}}, product});
            end
            assign scores[c*32+:32] = total;
        end
    endgenerate
endmodule

module argmax10 (
    input wire clk, rst, clear, enable,
    input wire [3:0] class_index,
    input wire [319:0] scores,
    output reg [3:0] prediction
);
    wire signed [31:0] candidate = scores[class_index*32+:32];
    reg signed  [31:0] best;
    always @(posedge clk) begin
        if (rst || clear) begin
            prediction <= 0;
            best <= 0;
        end else if (enable && (class_index == 0 || candidate > best)) begin
            best <= candidate;
            prediction <= class_index;
        end
    end
endmodule
