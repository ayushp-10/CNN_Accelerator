`timescale 1ns/1ps

module window3x3 (
    input wire clk, rst, clear, accept,
    input wire [4:0] pixel,
    input wire [5:0] index,
    output reg valid,
    output reg [44:0] taps
);
    wire [2:0] col = index[2:0];
    wire [2:0] row = index[5:3];
    reg [4:0] line1[0:7];
    reg [4:0] line2[0:7];
    reg [4:0] a0, a1, b0, b1, c0, c1;
    always @(posedge clk) begin
        if (rst || clear) begin
            valid <= 1'b0;
        end else begin
            valid <= accept && (col >= 2) && (row >= 2);
            if (accept) begin
                line1[col] <= pixel;
                line2[col] <= line1[col];
                a0 <= a1;
                a1 <= line2[col];
                b0 <= b1;
                b1 <= line1[col];
                c0 <= c1;
                c1 <= pixel;

                taps <= {pixel, c1, c0, line1[col], b1, b0, line2[col], a1, a0};
            end
        end
    end
endmodule
